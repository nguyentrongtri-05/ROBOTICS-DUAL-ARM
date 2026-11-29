function T = userFrameFromDef(d)
    T = trvec2tform_local(d(1:3) / 1000) * rotz_tform(deg2rad(d(4)));
end
