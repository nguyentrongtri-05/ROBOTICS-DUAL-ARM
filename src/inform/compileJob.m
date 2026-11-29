function prog = compileJob(lines)
    lines = cellstr(lines);
    lines = lines(:);
    prog.name = '';
    prog.raw = lines;
    prog.lines = {};
    prog.rawIdx = zeros(0, 1);
    prog.labels = containers.Map('KeyType', 'char', 'ValueType', 'double');
    prog.posC = containers.Map('KeyType', 'char', 'ValueType', 'any');
    prog.posP = containers.Map('KeyType', 'char', 'ValueType', 'any');
    prog.posRaw = containers.Map('KeyType', 'char', 'ValueType', 'double');
    instIdx = find(strcmpi(strtrim(lines), '//INST'), 1);
    if isempty(instIdx)
        regionStart = 1;
    else
        regionStart = instIdx + 1;
    end
    for i = 1:numel(lines)
        lin = strtrim(lines{i});
        if isempty(lin), continue; end
        tokN = regexp(lin, '^//NAME\s+(\S+)', 'tokens', 'once', 'ignorecase');
        if ~isempty(tokN)
            prog.name = upper(tokN{1});
            continue;
        end
        tokV = regexp(lin, '^([CP])(\d+)\s*=\s*([-+\d\.eE,\s]+)$', 'tokens', 'once', 'ignorecase');
        if ~isempty(tokV)
            vals = sscanf(strrep(tokV{3}, ',', ' '), '%f')';
            name = upper([tokV{1}, tokV{2}]);
            if name(1) == 'C' && numel(vals) >= 6
                prog.posC(name) = vals(1:6);
                prog.posRaw(name) = i;
            elseif name(1) == 'P' && numel(vals) >= 3
                if numel(vals) < 6
                    vals = [vals(1:3), 180, 0, 0];
                end
                prog.posP(name) = vals(1:6);
                prog.posRaw(name) = i;
            end
            continue;
        end
        if startsWith(lin, '/') || i < regionStart
            continue;
        end
        prog.lines{end+1, 1} = lin;
        prog.rawIdx(end+1, 1) = i;
        if startsWith(lin, '*')
            lbl = upper(regexp(lin, '^\*\w+', 'match', 'once'));
            if ~isempty(lbl)
                prog.labels(lbl) = numel(prog.lines);
            end
        end
    end
end
