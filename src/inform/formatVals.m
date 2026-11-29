function s = formatVals(v, fmt)
    parts = arrayfun(@(x) sprintf(fmt, x), v, 'UniformOutput', false);
    s = strjoin(parts, ',');
end
