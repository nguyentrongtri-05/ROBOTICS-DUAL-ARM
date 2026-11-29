function showHitBox(app, bx)
    set(app.G.hHitBox, 'Vertices', boxVertices(bx(1, :), bx(2, :)), 'Visible', 'on');
    app.S.hitVisible = true;
end

function V = boxVertices(mn, mx)
    V = [mn(1) mn(2) mn(3); mx(1) mn(2) mn(3); mx(1) mx(2) mn(3); mn(1) mx(2) mn(3); ...
         mn(1) mn(2) mx(3); mx(1) mn(2) mx(3); mx(1) mx(2) mx(3); mn(1) mx(2) mx(3)];
end
