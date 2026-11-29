function releaseAxis(app, ax)
% RELEASEAXIS  Tra truc ve trang thai tu do (xem claimAxis).
    if app.S.axisOwner(ax) == app.S.curTask
        app.S.axisOwner(ax) = -1;
    end
end
