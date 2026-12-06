using Toybox.Activity;
using Toybox.ActivityRecording;
using Toybox.Attention;
using Toybox.Lang;
using Toybox.Sensor;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Timer;
using Toybox.WatchUi;

enum {
    ST_IDLE,   // start screen
    ST_PREP,   // walk-to-water countdown
    ST_WATER,  // in the water, clock running
    ST_RECOVERY, // out of the water, heart rate recovery countdown
    ST_DONE    // out, summary: save or discard
}

// The dip itself: state machine, clock, heart rate and the Garmin activity.
class DipModel {

    const MAX_SAMPLES = 360;   // keeps one stored dip well under the storage limit
    const MAX_PRE = 300;       // newest 5 min of the walk
    const MAX_POST = 600;      // up to 10 min of recovery

    var state = ST_IDLE;
    var hr = null;             // latest heart rate, null when the sensor has none
    var prepLeft = 0;
    var waterSec = 0;
    var targetHit = false;
    var samples = [];          // in-water HR, one per second, 0 = no reading
    var preSamples = [];       // HR while walking to the water, one per second, 0 = no reading
    var postSamples = [];      // HR after STOP (recovery), one per second, 0 = no reading
    var hrEntry = null;        // HR at the moment of entering the water
    var lastDipId = null;      // id of the dip saved last (to follow its upload)
    var recTarget = 0;         // recovery seconds chosen for this dip
    var dialogOpen = false;    // the "discard?" question is on top of the recovery screen
    var baseline = null;       // resting HR from "baseline + walk" (median), set at STOP
    var backSec = null;        // recovery second when the HR was back near the baseline
    hidden var nearRun = 0;    // consecutive recovery seconds at or below baseline + BACK_MARGIN
    hidden var wasAbove = false; // HR was above baseline + BACK_MARGIN during recovery (else no buzz)
    const BACK_MARGIN = 10;    // "back to baseline" = within 10 bpm (same rule as the phone app)

    hidden var timer;
    hidden var session = null;
    hidden var waterStartMs = 0;
    hidden var waterStart = null;  // Time.Moment
    hidden var idleTicks = 0;
    hidden var lastPressMs = null;

    function initialize() {
        try {
            Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
            Sensor.enableSensorEvents(method(:onSensor));
        } catch (e) {
        }
        timer = new Timer.Timer();
        timer.start(method(:onTick), 1000, true);
    }

    function onSensor(info as Sensor.Info) as Void {
        if (info != null && info.heartRate != null) {
            hr = info.heartRate;
        }
    }

    function onTick() as Void {
        var ai = Activity.getActivityInfo();
        if (ai != null && ai.currentHeartRate != null) {
            hr = ai.currentHeartRate;
        }
        if (state == ST_PREP) {
            preSamples.add(hr == null ? 0 : hr);
            if (preSamples.size() > MAX_PRE) {
                preSamples = preSamples.slice(preSamples.size() - MAX_PRE, null);
            }
            prepLeft -= 1;
            if (prepLeft <= 0) {
                enterWater();
            }
        } else if (state == ST_WATER) {
            waterSec = (System.getTimer() - waterStartMs) / 1000;
            samples.add(hr == null ? 0 : hr);
            var t = Settings.targetSec();
            if (!targetHit && t > 0 && waterSec >= t) {
                targetHit = true;
                buzz(3);
            } else if (waterSec > 0 && waterSec % 60 == 0) {
                buzz(1);
            }
        } else if (state == ST_RECOVERY) {
            postSamples.add(hr == null ? 0 : hr);
            if (backSec == null && baseline != null) {
                if (hr != null && hr > 0 && hr <= baseline + BACK_MARGIN) {
                    nearRun += 1;
                    if (nearRun >= 3) {          // 3 s in a row, so one odd reading does not count
                        backSec = postSamples.size() - 3;
                        if (wasAbove) {          // already at baseline when getting out: no buzz
                            buzz(2);
                        }
                    }
                } else {
                    nearRun = 0;
                    if (hr != null && hr > 0) { wasAbove = true; }
                }
            }
            if (postSamples.size() >= recTarget) {
                endRecovery(true);
            }
        } else if (state == ST_IDLE) {
            // retry pending uploads every two minutes while the app is open
            idleTicks += 1;
            if (idleTicks % 120 == 0 && Queue.size() > 0) {
                gUploader.flush();
            }
        }
        WatchUi.requestUpdate();
    }

    // START button: the one button that moves the dip forward.
    function primary() {
        // one press = one step, even if the button bounces or a wet finger
        // presses twice
        // (System.getTimer() counts from boot and turns negative after ~25 days,
        // so only the difference is used, never a fixed start value)
        var now = System.getTimer();
        if (lastPressMs != null) {
            var d = now - lastPressMs;
            if (d >= 0 && d < 800) {
                return true;
            }
        }
        lastPressMs = now;
        if (state == ST_IDLE) {
            begin();
        } else if (state == ST_PREP) {
            enterWater();
        } else if (state == ST_WATER) {
            stop();
        } else if (state == ST_DONE) {
            save();
        }
        WatchUi.requestUpdate();
        return true;
    }

    function begin() {
        samples = [];
        preSamples = [];
        postSamples = [];
        waterSec = 0;
        targetHit = false;
        hrEntry = null;
        startSession();
        var p = Settings.prepSec();
        if (p > 0) {
            prepLeft = p;
            state = ST_PREP;
            buzz(1);
        } else {
            enterWater();
        }
    }

    function enterWater() {
        state = ST_WATER;
        waterStartMs = System.getTimer();
        waterStart = Time.now();
        waterSec = 0;
        hrEntry = hr;
        if (session != null && session.isRecording()) {
            session.addLap();   // lap 1 = walk to water, lap 2 = in the water
        }
        buzz(2);
    }

    function stop() {
        waterSec = (System.getTimer() - waterStartMs) / 1000;
        recTarget = Settings.recoverySec();
        if (recTarget > MAX_POST) { recTarget = MAX_POST; }
        baseline = calcBaseline();
        backSec = null;
        nearRun = 0;
        wasAbove = false;
        state = recTarget > 0 ? ST_RECOVERY : ST_DONE;
        if (session != null && session.isRecording()) {
            session.stop();
        }
        buzz(2);
    }

    // Recovery over (time up, or ended early with the button): show the result.
    function endRecovery(buzzIt) {
        if (state != ST_RECOVERY) {
            return;
        }
        state = ST_DONE;
        if (buzzIt) {
            buzz(1);
        }
        if (!dialogOpen) {
            WatchUi.switchToView(new DoneView(), new DoneDelegate(), WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function cancelPrep() {
        discardSession();
        state = ST_IDLE;
        WatchUi.requestUpdate();
    }

    function save() {
        if (session != null) {
            session.save();
            session = null;
        }
        var row = buildRow();
        lastDipId = row["dipId"];
        Queue.add(row);
        state = ST_IDLE;
        gUploader.flush();
    }

    function discard() {
        discardSession();
        state = ST_IDLE;
        WatchUi.requestUpdate();
    }

    // App is closing (or being closed by the system): never lose a dip.
    function shutdown() {
        if (timer != null) {
            timer.stop();
        }
        try {
            Sensor.enableSensorEvents(null);
        } catch (e) {
        }
        if (state == ST_WATER) {
            stop();
        }
        if (state == ST_DONE || state == ST_RECOVERY) {
            save();
        } else if (state == ST_PREP) {
            discardSession();
        }
    }

    // ---- statistics -----------------------------------------------------

    // [avg, min, max] over samples with a reading, or nulls when none.
    function hrStats() {
        var sum = 0;
        var n = 0;
        var lo = null;
        var hi = null;
        for (var i = 0; i < samples.size(); i++) {
            var v = samples[i];
            if (v > 0) {
                sum += v;
                n += 1;
                if (lo == null || v < lo) { lo = v; }
                if (hi == null || v > hi) { hi = v; }
            }
        }
        return [n > 0 ? (sum + n / 2) / n : null, lo, hi];
    }

    // Share of seconds with a heart-rate reading, 0..100.
    function hrCoverage() {
        if (samples.size() == 0) {
            return 0;
        }
        var n = 0;
        for (var i = 0; i < samples.size(); i++) {
            if (samples[i] > 0) { n += 1; }
        }
        return n * 100 / samples.size();
    }

    // ---- internals ------------------------------------------------------

    // "a,b,c" of all values (no downsampling). Built in chunks of 20 so the
    // long string comes from few concatenations, not one per value.
    hidden function joinAll(a) {
        var out = "";
        var n = a.size();
        for (var i = 0; i < n; i += 20) {
            var chunk = "";
            var e = i + 20 < n ? i + 20 : n;
            for (var j = i; j < e; j++) {
                chunk += (j == i ? "" : ",") + a[j].toString();
            }
            out += (i == 0 ? "" : ",") + chunk;
        }
        return out;
    }

    hidden function startSession() {
        session = null;
        if (!Settings.recordActivity() || !(Toybox has :ActivityRecording)) {
            return;
        }
        try {
            session = ActivityRecording.createSession({
                :name => "Ice bath",
                :sport => Activity.SPORT_GENERIC,
                :subSport => Activity.SUB_SPORT_GENERIC
            });
            session.start();
        } catch (e) {
            session = null;
        }
    }

    hidden function discardSession() {
        if (session != null) {
            if (session.isRecording()) {
                session.stop();
            }
            session.discard();
            session = null;
        }
    }

    // Median of the last 30 readings of "baseline + walk" (at least 10 readings),
    // else the heart rate at entry; null when there is none.
    hidden function calcBaseline() {
        var a = [];
        var n = preSamples.size();
        for (var i = (n > 30 ? n - 30 : 0); i < n; i++) {
            if (preSamples[i] > 0) { a.add(preSamples[i]); }
        }
        if (a.size() < 10) {
            return (hrEntry != null && hrEntry > 0) ? hrEntry : null;
        }
        // insertion sort (at most 30 values)
        for (var i = 1; i < a.size(); i++) {
            var v = a[i];
            var j = i - 1;
            while (j >= 0 && a[j] > v) { a[j + 1] = a[j]; j -= 1; }
            a[j + 1] = v;
        }
        var m = a.size() / 2;
        return a.size() % 2 == 1 ? a[m] : (a[m - 1] + a[m]) / 2;
    }

    hidden function buzz(times) {
        if (Attention has :backlight) {
            try { Attention.backlight(true); } catch (e) { }
        }
        if (!(Attention has :vibrate)) {
            return;
        }
        var p = [];
        for (var i = 0; i < times; i++) {
            if (i > 0) { p.add(new Attention.VibeProfile(0, 200)); }
            p.add(new Attention.VibeProfile(100, 350));
        }
        Attention.vibrate(p);
    }

    // One dip in the row format of the Ice Bath Log phone app (same fields as
    // its Sheet sync), plus the heart-rate fields.
    hidden function buildRow() {
        var t = waterStart != null ? waterStart : Time.now();
        var g = Gregorian.info(t, Time.FORMAT_SHORT);
        var secs = t.value();
        var id = "w" + secs.toString();
        var who = Settings.name();

        // downsample long dips so the stored row stays small
        var step = 1;
        while (samples.size() / step > MAX_SAMPLES) {
            step += 1;
        }
        var series = "";
        for (var i = 0; i < samples.size(); i += step) {
            series += (i == 0 ? "" : ",") + samples[i].toString();
        }

        var s = hrStats();
        return {
            "key" => id + "|" + who,
            "dipId" => id,
            "timestamp" => (secs.toLong() * 1000l).toString(),
            "date" => g.year.format("%04d") + "-" + g.month.format("%02d") + "-" + g.day.format("%02d"),
            "time" => g.hour.format("%02d") + ":" + g.min.format("%02d"),
            "name" => who,
            "seconds" => waterSec,
            "style" => "",
            "recordedBy" => "garmin",
            "hrAvg" => s[0] == null ? "" : s[0],
            "hrMin" => s[1] == null ? "" : s[1],
            "hrMax" => s[2] == null ? "" : s[2],
            "hrEntry" => hrEntry == null ? "" : hrEntry,
            "hrCoverage" => hrCoverage(),
            "hrStepSec" => step,
            "hrSeries" => series,
            "hrPre" => joinAll(preSamples),
            "hrPost" => joinAll(postSamples),
            "recoverySec" => postSamples.size()
        };
    }
}
