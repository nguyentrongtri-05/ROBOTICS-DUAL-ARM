function lines = readLinesFromFile(filePath)
    lines = {};
    try
        txt = fileread(filePath);
    catch
        return;
    end
    if ~isempty(txt) && txt(1) == char(65279)
        txt(1) = [];
    end
    txt = strrep(txt, char(13), '');
    lines = strsplit(txt, char(10))';
    while ~isempty(lines) && isempty(strtrim(lines{end}))
        lines(end) = [];
    end
end
