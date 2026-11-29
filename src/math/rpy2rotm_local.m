function R = rpy2rotm_local(r, p, y)
    cz = cos(y); sz = sin(y);
    cy = cos(p); sy = sin(p);
    cx = cos(r); sx = sin(r);
    R = [cz*cy, cz*sy*sx - sz*cx, cz*sy*cx + sz*sx;
         sz*cy, sz*sy*sx + cz*cx, sz*sy*cx - cz*sx;
         -sy,   cy*sx,            cy*cx];
end
