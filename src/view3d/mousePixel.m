function pt = mousePixel(app)
    figPix = getpixelposition(app.fig);
    cp = get(app.fig, 'CurrentPoint');
    pt = cp(1, 1:2) .* figPix(3:4);
end
