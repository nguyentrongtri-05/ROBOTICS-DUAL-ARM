function resetRack(app)
    % 4 khay moi rong (A1/A2 phia R1, B1/B2 phia R2); 2 ngan keo May phan tich mo san
    app.S.racks = newRacks();
    app.S.an = newAnalyzer();
end
