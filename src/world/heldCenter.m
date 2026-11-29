function c = heldCenter(app, Ttcp, k)
% HELDCENTER  Tam phoi mau k (dang duoc hut) trong he world.
    p = Ttcp * [app.S.smp(k).grip(:); 1];
    c = p(1:3)';
end
