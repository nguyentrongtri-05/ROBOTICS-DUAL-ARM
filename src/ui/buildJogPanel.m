function buildJogPanel(app, parent)
    cJ = [0.19 0.22 0.27];
    pJog = uipanel('Parent', parent, ...
        'Title', '3. JOG KHOP (S-L-U-R-B-T) & JOG DE-CAC (X-Y-Z-Rx-Ry-Rz)  [JOINT: nut X..Rz = J1..J6]', ...
        'FontWeight', 'bold', 'ForegroundColor', [0.75 0.90 1.0], 'BackgroundColor', cJ, ...
        'Units', 'normalized', 'Position', [0.012 0.508 0.976 0.247]);

    app.UI.sldJoint = gobjects(1, 6);
    app.UI.edtJoint = gobjects(1, 6);
    for jj = 1:6
        yP = 0.845 - (jj-1)*0.135;
        limJ = app.S.jointLimitsDeg(jj, :);
        mkTxt(pJog, sprintf('%s:', app.S.jointNames{jj}), [0.010 yP 0.095 0.12], 'w', cJ, 8, 'left');
        mkBtn(pJog, '-', [0.108 yP 0.045 0.12], [0.28 0.33 0.42], @(~,~) onStepJoint(app, jj, -1), 9);
        app.UI.sldJoint(jj) = uicontrol('Parent', pJog, 'Style', 'slider', ...
            'Min', limJ(1), 'Max', limJ(2), 'Value', app.S.qDeg(1, jj), ...
            'SliderStep', [1/(limJ(2)-limJ(1)), 10/(limJ(2)-limJ(1))], ...
            'Units', 'normalized', 'Position', [0.156 yP 0.235 0.12], ...
            'Tooltip', sprintf('Gioi han mem: [%.0f, %.0f] deg', limJ(1), limJ(2)), ...
            'Callback', @(src,~) onSliderJoint(app, jj, src.Value));
        mkBtn(pJog, '+', [0.395 yP 0.045 0.12], [0.28 0.33 0.42], @(~,~) onStepJoint(app, jj, +1), 9);
        app.UI.edtJoint(jj) = mkEdit(pJog, sprintf('%.1f', app.S.qDeg(1, jj)), [0.443 yP 0.082 0.12], ...
            @(src,~) onEditJoint(app, jj, src.String), [0.4 1 0.7]);
    end

    yR = 0.035;
    mkTxt(pJog, 'EXTA(°):', [0.010 yR 0.095 0.12], [1 0.85 0.35], cJ, 8, 'left');
    mkBtn(pJog, '-45', [0.108 yR 0.045 0.12], [0.35 0.30 0.20], @(~,~) onSetRotary(app, app.S.rotaryAngleDeg - 45), 7.5);
    app.UI.sldRotary = uicontrol('Parent', pJog, 'Style', 'slider', 'Min', -180, 'Max', 180, 'Value', 0, ...
        'Units', 'normalized', 'Position', [0.156 yR 0.235 0.12], ...
        'Callback', @(src,~) onSetRotary(app, src.Value));
    mkBtn(pJog, '+45', [0.395 yR 0.045 0.12], [0.35 0.30 0.20], @(~,~) onSetRotary(app, app.S.rotaryAngleDeg + 45), 7.5);
    app.UI.edtRotary = mkEdit(pJog, '0.0', [0.443 yR 0.082 0.12], ...
        @(src,~) onSetRotary(app, str2double(src.String)), [1 0.85 0.35]);

    cartAx = {'X', 'Y', 'Z', 'Rx', 'Ry', 'Rz'};
    cartCol = {[0.70 0.22 0.22], [0.20 0.55 0.28], [0.20 0.38 0.72], ...
               [0.55 0.32 0.20], [0.25 0.48 0.42], [0.42 0.28 0.62]};
    app.UI.btnCartNeg = gobjects(1, 6);
    app.UI.btnCartPos = gobjects(1, 6);
    for cc = 1:6
        rI = mod(cc-1, 3);
        cI = floor((cc-1)/3);
        xB = 0.535 + cI * 0.232;
        yB = 0.80 - rI * 0.165;
        app.UI.btnCartNeg(cc) = mkBtn(pJog, [cartAx{cc}, '-'], [xB, yB, 0.112, 0.145], cartCol{cc}, ...
            @(~,~) onCartesianJog(app, cc, -1), 8.5);
        app.UI.btnCartPos(cc) = mkBtn(pJog, [cartAx{cc}, '+'], [xB + 0.116, yB, 0.112, 0.145], cartCol{cc}, ...
            @(~,~) onCartesianJog(app, cc, +1), 8.5);
    end

    app.UI.btnGrip = mkBtn(pJog, 'OT#1 HUT: OFF', [0.535 0.255 0.148 0.15], [0.35 0.35 0.40], @(src, evt) onToggleGripper(app, src, evt), 7.8);
    mkBtn(pJog, 'HOME POS', [0.687 0.255 0.148 0.15], [0.28 0.42 0.58], @(src, evt) onGoHome(app, src, evt), 7.8);
    mkBtn(pJog, '+MOVJ -> JOB', [0.839 0.255 0.153 0.15], [0.18 0.48 0.72], @(~,~) onTeachMove(app, 'MOVJ'), 7.8);
    app.UI.btnConv1 = mkBtn(pJog, 'BT1: OFF', [0.535 0.035 0.095 0.15], [0.14 0.40 0.28], @(~,~) onToggleOutputBtn(app, 3), 7.5);
    app.UI.btnConv2 = mkBtn(pJog, 'BT2: OFF', [0.634 0.035 0.095 0.15], [0.10 0.36 0.45], @(~,~) onToggleOutputBtn(app, 4), 7.5);
    mkBtn(pJog, 'CAP PHOI', [0.733 0.035 0.100 0.15], [0.55 0.38 0.18], @(src, evt) onResetSample(app, src, evt), 7.5);
    app.UI.chkKeyJog = mkChk(pJog, 'Jog phim', [0.840 0.045 0.155 0.13], app.S.keyJog, @(src, evt) onToggleKeyJog(app, src, evt), cJ);
    app.UI.chkKeyJog.Tooltip = sprintf(['Giu phim de jog lien tuc:\n 1..6 = truc +, Q W E R T Y = truc -\n', ...
        ' 7 / U = EXTA +/-, ESC = HOLD\n(JOINT: J1..J6, cac he khac: X Y Z Rx Ry Rz)']);
end
