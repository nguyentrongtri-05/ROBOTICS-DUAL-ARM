function r = rackHeldBy(app)
    % 0 = khay khong bi hut, 1 / 2 = robot dang hut khay
    r = 0;
    if strcmp(app.S.rack.state, 'r1_grip'), r = 1; end
    if strcmp(app.S.rack.state, 'r2_grip'), r = 2; end
end
