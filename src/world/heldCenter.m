function c = heldCenter(app, Ttcp)
    p = Ttcp * [app.S.gripOffset(:); 1];
    c = p(1:3)';
end
