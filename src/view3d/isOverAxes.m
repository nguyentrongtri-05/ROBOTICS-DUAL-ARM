function inside = isOverAxes(app)
    inside = false;
    try
        pt = mousePixel(app);
        axPix = getpixelposition(app.ax, true);
        inside = pt(1) >= axPix(1) && pt(1) <= axPix(1) + axPix(3) && ...
                 pt(2) >= axPix(2) && pt(2) <= axPix(2) + axPix(4);
    catch
    end
end
