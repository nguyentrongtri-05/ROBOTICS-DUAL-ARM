function T = rotx_tform(a)
    T = eye(4);
    T(1:3, 1:3) = rotx_3x3(a);
end
