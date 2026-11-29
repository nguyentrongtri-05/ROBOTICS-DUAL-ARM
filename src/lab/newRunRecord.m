function rr = newRunRecord(app)
    rr = struct();
    rr.job = app.S.jobName;
    rr.jobLines = app.S.jobLines;
    rr.mode = app.S.mode;
    rr.startSim = app.S.simTime;
    rr.endSim = NaN;
    rr.stopReason = '';
    rr.alarms = 0;
    rr.outEverOn = false(1, 8);
    rr.cycleTimes = [];
    rr.minOvr = app.S.ovrPct;
    rr.places = {};
end
