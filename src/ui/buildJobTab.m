function buildJobTab(app, t, cBG)
    app.UI.lblJobName = mkTxt(t, 'JOB: ---', [0.010 0.925 0.30 0.06], [1 0.85 0.35], cBG, 9, 'left');
    cG = [0.32 0.36 0.44];
    mkBtn(t, 'NEW',       [0.315 0.925 0.080 0.065], cG, @(src, evt) onNewJob(app, src, evt), 7.8);
    mkBtn(t, 'LOAD .JBI', [0.398 0.925 0.100 0.065], cG, @(src, evt) onLoadJBIFile(app, src, evt), 7.8);
    mkBtn(t, 'SAVE .JBI', [0.501 0.925 0.100 0.065], cG, @(src, evt) onSaveJBIFile(app, src, evt), 7.8);
    mkBtn(t, 'MAU LAB',   [0.604 0.925 0.090 0.065], cG, @(src, evt) onLoadDefaultInform(app, src, evt), 7.8);
    mkBtn(t, 'CHECK',     [0.697 0.925 0.085 0.065], [0.30 0.45 0.30], @(src, evt) onCheckJob(app, src, evt), 7.8);
    app.UI.btnTextMode = mkBtn(t, 'CHE DO TEXT', [0.785 0.925 0.205 0.065], [0.40 0.32 0.50], @(src, evt) onToggleTextMode(app, src, evt), 7.8);

    app.UI.lstJob = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
        'FontName', 'Consolas', 'FontSize', 9, ...
        'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.88 0.96 0.88], ...
        'Units', 'normalized', 'Position', [0.010 0.300 0.640 0.615], ...
        'Callback', @(src, evt) onListSelect(app, src, evt));
    app.UI.edtText = uicontrol('Parent', t, 'Style', 'edit', 'Max', 2, 'Min', 0, 'String', {''}, ...
        'FontName', 'Consolas', 'FontSize', 9, ...
        'BackgroundColor', [0.10 0.08 0.13], 'ForegroundColor', [0.95 0.90 0.80], ...
        'HorizontalAlignment', 'left', 'Visible', 'off', ...
        'Units', 'normalized', 'Position', [0.010 0.300 0.640 0.615]);

    % Cot ben phai: Day diem & sua dong
    xR = 0.658; wF = 0.332; wH = 0.163;
    mkTxt(t, 'DAY DIEM (chen SAU con tro):', [xR 0.865 wF 0.05], [0.8 0.9 1], cBG, 7.8, 'left');
    mkBtn(t, '+ MOVJ', [xR 0.785 wH 0.075], [0.18 0.48 0.72], @(~,~) onTeachMove(app, 'MOVJ'), 8);
    mkBtn(t, '+ MOVL', [xR+wH+0.006 0.785 wH 0.075], [0.16 0.58 0.45], @(~,~) onTeachMove(app, 'MOVL'), 8);
    mkBtn(t, '+ MOVC', [xR 0.705 wH 0.075], [0.20 0.50 0.55], @(~,~) onTeachMove(app, 'MOVC'), 8);
    mkBtn(t, '+ MOVL P', [xR+wH+0.006 0.705 wH 0.075], [0.22 0.45 0.38], @(~,~) onTeachMove(app, 'MOVLP'), 8);
    mkTxt(t, 'VJ=', [xR 0.630 0.040 0.055], 'w', cBG, 7.5, 'left');
    app.UI.edtVJ = mkEdit(t, sprintf('%.2f', app.S.vjTeach), [xR+0.040 0.630 0.065 0.065], '', [0.4 1 0.7]);
    mkTxt(t, 'V=', [xR+0.110 0.630 0.030 0.055], 'w', cBG, 7.5, 'left');
    app.UI.edtV = mkEdit(t, sprintf('%.1f', app.S.vTeach), [xR+0.140 0.630 0.065 0.065], '', [0.4 1 0.7]);
    mkTxt(t, 'PL', [xR+0.210 0.630 0.030 0.055], 'w', cBG, 7.5, 'left');
    app.UI.popPL = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', {'-', '0', '1', '2', '3', '4'}, ...
        'Value', 1, 'FontSize', 8, 'Units', 'normalized', 'Position', [xR+0.240 0.630 0.092 0.065]);
    mkBtn(t, 'MODIFY POS (ghi de diem)', [xR 0.545 wF 0.075], [0.62 0.42 0.12], @(src, evt) onModifyPos(app, src, evt), 8);
    mkBtn(t, 'XOA DONG', [xR 0.462 wH 0.075], [0.62 0.22 0.22], @(src, evt) onDeleteLine(app, src, evt), 8);
    mkBtn(t, 'UNDO',     [xR+wH+0.006 0.462 wH 0.075], [0.38 0.38 0.45], @(src, evt) onUndo(app, src, evt), 8);
    mkBtn(t, 'DONG LEN', [xR 0.380 wH 0.075], [0.30 0.34 0.42], @(~,~) onMoveLine(app, -1), 8);
    mkBtn(t, 'DONG XUONG', [xR+wH+0.006 0.380 wH 0.075], [0.30 0.34 0.42], @(~,~) onMoveLine(app, +1), 8);
    mkBtn(t, 'CON TRO -> 0000', [xR 0.300 wF 0.072], [0.25 0.32 0.45], @(~,~) setCursor(app, 1), 8);

    % Dong soan lenh
    app.UI.popTemplate = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', getInstructionTemplates(), ...
        'Value', 1, 'FontName', 'Consolas', 'FontSize', 8, 'Units', 'normalized', ...
        'Position', [0.010 0.215 0.255 0.070], 'Callback', @(src, evt) onTemplate(app, src, evt));
    app.UI.btnInstrHelp = mkBtn(t, '?', [0.270 0.215 0.040 0.072], [0.20 0.45 0.72], @(src, evt) onInstrHelp(app, src, evt), 9);
    app.UI.btnInstrHelp.Tooltip = 'Xem cu phap & giai thich cua lenh dang go (tab HUONG DAN)';
    app.UI.edtLine = mkEdit(t, '', [0.315 0.215 0.435 0.072], '', [0.95 0.95 0.70]);
    app.UI.edtLine.FontName = 'Consolas';
    app.UI.edtLine.HorizontalAlignment = 'left';
    mkBtn(t, 'CHEN', [0.755 0.215 0.115 0.072], [0.20 0.52 0.35], @(src, evt) onInsertLine(app, src, evt), 8);
    mkBtn(t, 'SUA',  [0.875 0.215 0.115 0.072], [0.55 0.45 0.20], @(src, evt) onModifyLine(app, src, evt), 8);

    app.UI.lblExecLine = uicontrol('Parent', t, 'Style', 'text', ...
        'String', 'LINE [0000]: NOP', 'FontName', 'Consolas', 'FontSize', 8.2, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.10 0.20 0.28], 'ForegroundColor', [0.45 0.90 1.0], ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.010 0.140 0.980 0.062]);
    % Dong lenh dang chay cua task con PSTART (chi hien khi co task con)
    app.UI.lblSubLine = uicontrol('Parent', t, 'Style', 'text', ...
        'String', '', 'FontName', 'Consolas', 'FontSize', 8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.22 0.14 0.30], 'ForegroundColor', [1.0 0.80 0.45], ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.010 0.140 0.980 0.031], ...
        'Visible', 'off');

    mkBtn(t, '<< BWD', [0.010 0.020 0.120 0.105], [0.30 0.36 0.50], @(src, evt) onBwd(app, src, evt), 8.5);
    mkBtn(t, 'FWD >>', [0.135 0.020 0.120 0.105], [0.20 0.52 0.72], @(src, evt) onFwd(app, src, evt), 8.5);
    mkTxt(t, 'CHU KY:', [0.262 0.045 0.085 0.055], 'w', cBG, 7.8, 'left');
    app.UI.popCycle = uicontrol('Parent', t, 'Style', 'popupmenu', ...
        'String', {'STEP (1 lenh)', '1 CYCLE', 'AUTO (lien tuc)'}, 'Value', 2, ...
        'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
        'Position', [0.348 0.030 0.200 0.085], 'Callback', @(src, evt) onChangeCycle(app, src, evt));
    mkBtn(t, 'START (PLAY)', [0.555 0.020 0.225 0.105], [0.12 0.62 0.30], @(src, evt) onStart(app, src, evt), 8.5);
    mkBtn(t, 'HOLD', [0.785 0.020 0.205 0.105], [0.75 0.25 0.20], @(src, evt) onHold(app, src, evt), 8.5);
end
