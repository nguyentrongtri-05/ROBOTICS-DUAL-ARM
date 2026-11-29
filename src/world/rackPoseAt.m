function T = rackPoseAt(where, drawerPos)
    % Tu the khay tai tram ('station') hoac tren ngan keo ('drawer', drawerPos 0 = keo ra, 1 = vao trong may).
    g = rackGeom();
    if strcmp(where, 'drawer')
        T = trvec2tform_local([g.drawerXY(1) + g.drawerTravel * drawerPos, g.drawerXY(2), g.drawerZ]);
    else
        T = trvec2tform_local([g.stationXY, g.stationZ]);
    end
end
