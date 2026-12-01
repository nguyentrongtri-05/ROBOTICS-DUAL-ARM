function kinLayout(app)
% KINLAYOUT  Sap xep bang DONG HOC theo pixel: xep tu tren xuong, bang cao vua so hang,
%   cot chia deu theo be rong hien tai. Goi khi mo bang va khi bang doi kich thuoc.
    if ~isfield(app.UI, 'kinLay') || ~isvalid(app.UI.pKin), return; end
    hdrH = 30; rowH = 25; secH = 20; lineH = 16; gap = 5; pad = 6; stripH = 30;

    % Khung ngoai: dong thong tin + nut X tren cung, thanh trang thai duoi cung
    pp = getpixelposition(app.UI.pKin);
    W = pp(3); H = pp(4) - 18;               % tru phan tieu de panel
    if W < 50 || H < 80, return; end
    set(app.UI.btnKinClose, 'Units', 'pixels', 'Position', [W - 34, H - 26, 28, 24]);
    set(app.UI.lblKinFrame, 'Units', 'pixels', 'Position', [pad, H - 24, W - 46, 18]);
    set(app.UI.lblKinSing, 'Units', 'pixels', 'Position', [pad, pad, W - 2 * pad, 26]);
    set(app.UI.tabsKin, 'Units', 'pixels', 'Position', [pad, pad + 30, W - 2 * pad, H - 30 - 32]);
    drawnow;

    for t = 1:numel(app.UI.kinLay)
        L = app.UI.kinLay(t);
        tp = getpixelposition(L.tab);
        Wt = tp(3) - 2 * pad;
        y = tp(4) - stripH - pad;    % tru thanh tieu de tab
        for k = 1:numel(L.items)
            item = L.items{k};
            if isstruct(item)
                % Hang nhieu phan tu: x = [vi tri, be rong] theo ti le be rong tab
                h = item.hPx;
                y = y - h;
                for m = 1:numel(item.h)
                    set(item.h(m), 'Units', 'pixels', ...
                        'Position', [pad + item.x(m, 1) * Wt, y, item.x(m, 2) * Wt, h]);
                end
            elseif isa(item, 'matlab.ui.control.Table')
                nR = numel(item.RowName);
                h = hdrH + nR * rowH + 6;
                y = y - h;
                set(item, 'Units', 'pixels', 'Position', [pad, y, Wt, h]);
                % Cot chia theo trong so; chua cho cot ten hang + thanh cuon doc
                wt = item.UserData;
                rowHdr = 22 + 8 * max(cellfun(@numel, cellstr(item.RowName)));
                avail = Wt - rowHdr - 22;
                item.ColumnWidth = num2cell(max(34, floor(avail * wt / sum(wt))));
            elseif ~isempty(item.UserData)
                h = item.UserData * lineH + 4;     % ghi chu nhieu dong
                y = y - h;
                set(item, 'Units', 'pixels', 'Position', [pad, y, Wt, h]);
            else
                h = secH;                          % tieu de muc
                y = y - h;
                set(item, 'Units', 'pixels', 'Position', [pad, y, Wt, h]);
            end
            y = y - gap;
        end
    end
end
