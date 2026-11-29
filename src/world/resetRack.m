function resetRack(app)
    % Khay moi rong dat tai tram, ngan keo May phan tich mo san
    app.S.rackSlots(:) = false;
    app.S.rack.state = 'station';
    app.S.rack.T = rackPoseAt('station', 0);
    app.S.rack.gripT = eye(4);
    app.S.an.state = 'open';
    app.S.an.pos = 0;
    app.S.an.t = 0;
end
