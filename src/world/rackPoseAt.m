function T = rackPoseAt(where, drawerPos)
    % Tu the khay tai tram nap ('fill'), tram khay B ('station') hoac tren ngan keo
    % ('drawer', drawerPos 0 = keo ra, 1 = vao trong may).
    g = rackGeom();
    switch where
        case 'drawer'
            T = trvec2tform_local([g.drawerXY(1) + g.drawerTravel * drawerPos, g.drawerXY(2), g.drawerZ]);
        case 'fill'
            T = trvec2tform_local([g.fillXY, g.stationZ]);
        otherwise
            T = trvec2tform_local([g.stationXY, g.stationZ]);
    end
end
