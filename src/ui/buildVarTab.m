function buildVarTab(app, t, cBG)
    mkTxt(t, 'BIEN VI TRI JOB  (C: goc khop deg | P: X,Y,Z mm, Rx,Ry,Rz deg - WORLD)', ...
        [0.010 0.925 0.980 0.06], [1 0.85 0.35], cBG, 8, 'left');
    app.UI.lstVars = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
        'FontName', 'Consolas', 'FontSize', 8.5, ...
        'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.85 0.95 1.0], ...
        'Units', 'normalized', 'Position', [0.010 0.330 0.600 0.590], 'Callback', @(src, evt) onVarSelect(app, src, evt));
    xB = 0.620; wB = 0.370;
    mkBtn(t, 'DI TOI (MOVJ)', [xB 0.840 wB 0.075], [0.18 0.48 0.72], @(~,~) onGoToVar(app, 'MOVJ'), 8);
    mkBtn(t, 'DI TOI (MOVL)', [xB 0.758 wB 0.075], [0.16 0.58 0.45], @(~,~) onGoToVar(app, 'MOVL'), 8);
    mkBtn(t, 'GHI DE = TU THE HIEN TAI', [xB 0.676 wB 0.075], [0.62 0.42 0.12], @(src, evt) onOverwriteVar(app, src, evt), 8);
    mkBtn(t, '+ BIEN P MOI (TCP)', [xB 0.594 wB 0.075], [0.22 0.45 0.38], @(~,~) onNewVar(app, 'P'), 8);
    mkBtn(t, '+ BIEN C MOI (KHOP)', [xB 0.512 wB 0.075], [0.25 0.40 0.55], @(~,~) onNewVar(app, 'C'), 8);
    app.UI.edtVarVal = mkEdit(t, '', [xB 0.420 wB 0.075], '', [0.95 0.95 0.70]);
    app.UI.edtVarVal.FontName = 'Consolas';
    mkBtn(t, 'CAP NHAT GIA TRI', [xB 0.335 wB 0.075], [0.40 0.36 0.50], @(src, evt) onEditVarValue(app, src, evt), 8);

    mkTxt(t, 'THANH GHI (I: so nguyen, B: byte, R: so thuc)', [0.010 0.262 0.600 0.06], [0.5 0.9 1], cBG, 8, 'left');
    app.UI.lstRegs = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
        'FontName', 'Consolas', 'FontSize', 8.5, ...
        'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.95 0.85 1.0], ...
        'Units', 'normalized', 'Position', [0.010 0.020 0.600 0.240], 'Callback', @(src, evt) onRegSelect(app, src, evt));
    app.UI.edtReg = mkEdit(t, 'I000=0', [xB 0.150 wB 0.080], '', [0.95 0.95 0.70]);
    app.UI.edtReg.FontName = 'Consolas';
    mkBtn(t, 'GAN GIA TRI (vd: I001=5)', [xB 0.040 wB 0.090], [0.40 0.36 0.50], @(src, evt) onSetRegister(app, src, evt), 8);
end
