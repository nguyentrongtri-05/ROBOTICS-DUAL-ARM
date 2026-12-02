function T = rackPoseAt(stIdx, drawerPos)
    % Tu the khay tai tram stIdx (chi so trong rackGeom().st, hoac key 'F1'...).
    % Tram dau vao May PT ('drawer'): drawerPos 0 = ngan keo keo ra, 1 = vao trong may (+Y).
    g = rackGeom();
    if ischar(stIdx), stIdx = rackStation(stIdx); end
    if nargin < 2, drawerPos = 0; end
    s = g.st(stIdx);
    p = [s.xy, s.z];
    if strcmp(s.kind, 'drawer')
        p(2) = p(2) + g.drawerTravel * drawerPos;
    end
    T = trvec2tform_local(p) * rotz_tform(deg2rad(s.yaw));
end
