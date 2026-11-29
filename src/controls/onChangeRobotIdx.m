function onChangeRobotIdx(app, r)
    app.UI.popRobot.Value = r;
    onChangeRobot(app, app.UI.popRobot, []);
end
