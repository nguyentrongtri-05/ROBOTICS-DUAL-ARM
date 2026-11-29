function ensureContext(app)
    if ~isempty(app.S.ctx), return; end
    app.S.ctx = struct('prog', app.S.prog, 'pc', app.S.cursor, 'isMain', true);
    app.S.stack = {};
    [rob, frame, shiftOn, shiftVec] = runContextBefore(app, app.S.cursor);
    app.S.activeRobot = rob;
    app.UI.popRobot.Value = rob;
    app.S.runFrame = frame;
    app.S.shiftOn = shiftOn;
    app.S.shiftVec = shiftVec;
end
