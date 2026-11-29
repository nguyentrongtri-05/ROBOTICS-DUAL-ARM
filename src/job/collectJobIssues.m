function [errs, warns] = collectJobIssues(app)
% COLLECTJOBISSUES  Kiem tra job hien tai.
%   errs  - LOI: job khong chay dung (sai cu phap, bien / nhan chua khai bao...)
%   warns - CANH BAO: job chay duoc nhung de gap su co (WAIT khong co T=,
%           thieu toc do, MOVC dung mot minh...)
%   Moi phan tu co dang 'Dong 0003: <lenh>  ->  <giai thich>'.
    errs = {};
    warns = {};
    L = app.S.prog.lines;
    if isempty(L) || ~strcmpi(L{1}, 'NOP')
        errs{end+1} = 'Dong 0000 phai la NOP';
    end
    if isempty(L) || ~strcmpi(L{end}, 'END')
        errs{end+1} = 'Dong cuoi phai la END';
    end
    paired = movcPairs(L);
    for k = 1:numel(L)
        u = upper(strtrim(L{k}));
        e = validateInstr(u);
        if isempty(e)
            e = checkReferences(app, u);
        end
        if ~isempty(e)
            errs{end+1} = sprintf('Dong %04d: %s  ->  %s', k - 1, L{k}, e); %#ok<AGROW>
            continue;
        end
        w = lineWarning(u, paired(k));
        if ~isempty(w)
            warns{end+1} = sprintf('Dong %04d: %s  ->  %s', k - 1, L{k}, w); %#ok<AGROW>
        end
    end
end

function w = lineWarning(u, movcPaired)
    w = '';
    % WAIT theo bien (B001=1...) la bat tay giua 2 task PSTART -> cho khong gioi han la binh thuong
    if startsWith(u, 'WAIT ') && isempty(regexp(u, '\sT\s*=\s*[\d\.]+\s*$', 'once')) && ...
            isempty(regexp(u, '^WAIT\s+[IBR]\d', 'once'))
        w = 'WAIT khong co T= : neu tin hieu khong den, job se cho mai. Nen them T=<giay>, vd T=5.00';
    elseif ~isempty(regexp(u, '^MOVJ\s', 'once')) && isempty(regexp(u, '\<EXTA\s*=', 'once')) ...
            && isempty(regexp(u, '\<VJ\s*=', 'once'))
        w = 'MOVJ khong co VJ= : dung toc do mac dinh VJ=25';
    elseif ~isempty(regexp(u, '^(MOVL|MOVC|IMOV)\s', 'once')) && isempty(regexp(u, '\<V\s*=', 'once'))
        w = sprintf('%s khong co V= : dung toc do mac dinh V=100 mm/s', regexp(u, '^\w+', 'match', 'once'));
    elseif startsWith(u, 'MOVC') && ~movcPaired
        w = 'MOVC dung mot minh se chay THANG nhu MOVL. Cung tron can 2 dong MOVC lien tiep (diem giua + diem cuoi)';
    end
end

function paired = movcPairs(L)
% Ghep cap MOVC giong bo thong dich (execMotion): MOVC + MOVC ke tiep (bo qua ghi chu).
    paired = false(size(L));
    k = 1;
    while k <= numel(L)
        if startsWith(upper(strtrim(L{k})), 'MOVC')
            k2 = k + 1;
            while k2 <= numel(L) && isNoopLine(L{k2})
                k2 = k2 + 1;
            end
            if k2 <= numel(L) && startsWith(upper(strtrim(L{k2})), 'MOVC')
                paired([k, k2]) = true;
                k = k2 + 1;
                continue;
            end
        end
        k = k + 1;
    end
end
