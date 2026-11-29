function updateEnvCulling(ax, G)
% Che do "cat lop" nha xuong: an tuong/hang rao nam giua camera va o robot,
% de luon thay ro robot.
    if ~isfield(G, 'hEnv'), return; end
    E = G.hEnv;
    d = campos(ax) - camtarget(ax);
    tol = 1e-6;
    vis = struct('xmin', d(1) > -tol, 'xmax', d(1) < tol, ...
                 'ymin', d(2) > -tol, 'ymax', d(2) < tol);
    f = fieldnames(vis);
    for i = 1:numel(f)
        h = E.(f{i});
        if ~isvalid(h), continue; end
        v = 'off';
        if vis.(f{i}), v = 'on'; end
        if ~strcmp(get(h, 'Visible'), v)
            set(h, 'Visible', v);
        end
    end
end
