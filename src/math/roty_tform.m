function T = roty_tform(a)
    T = eye(4);
    c = cos(a); s = sin(a);
    T(1:3, 1:3) = [c 0 s; 0 1 0; -s 0 c];
end
