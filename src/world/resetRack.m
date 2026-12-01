function resetRack(app)
    % 2 khay moi rong: khay A tai tram nap, khay B tai tram khay B; ngan keo May phan tich mo san
    app.S.racks = newRacks();
    app.S.an.state = 'open';
    app.S.an.pos = 0;
    app.S.an.t = 0;
end
