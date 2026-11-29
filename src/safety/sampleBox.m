function [mn, mx, resting] = sampleBox(app)
    c = app.S.samplePos;
    resting = any(strcmp(app.S.sampleState, {'conv1', 'conv2', 'rotary', 'free', 'fallen'}));
    if strcmp(app.S.sampleState, 'fallen')
        mn = [c(1:2) - 0.024, c(3) - 0.018];
        mx = [c(1:2) + 0.024, c(3) + 0.018];
    else
        mn = [c(1:2) - 0.018, c(3) - 0.018];
        mx = [c(1:2) + 0.018, c(3) + 0.028];
    end
end
