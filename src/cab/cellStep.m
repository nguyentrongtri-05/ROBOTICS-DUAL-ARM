function cellStep(app)
% CELLSTEP  Mot buoc mo phong 20 ms khi job cua tu dang hien KHONG chay (khong co vong lap
%   runProgram) nhung tu khac dang chay nen: buoc task 'cab', the gioi, ghi du lieu.
    app.S.simTime = app.S.simTime + app.S.simDt;
    runSubTasks(app);
    stepWorld(app, app.S.simDt);
    recordSample(app);
end
