function T = rotz_tform(a)
    T = eye(4);
    c = cos(a); s = sin(a);
    T(1:3, 1:3) = [c -s 0; s c 0; 0 0 1];
end
