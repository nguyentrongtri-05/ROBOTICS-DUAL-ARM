function startJogHold(app, src, stepFn)
% STARTJOGHOLD  Nhan nut jog (chuot trai): buoc 1 lan ngay (nhu nhap 1 lan), giu qua S.jogHoldDelay
%   thi jog lien tuc theo nhip timer the gioi (jogHoldTick), nha chuot thi dung (stopJogHold).
%   stepFn(scale): jog scale buoc. Nut jog dat Enable = 'inactive' de ButtonDownFcn bat duoc chuot trai.
    if ~any(strcmp(get(app.fig, 'SelectionType'), {'normal', 'open'})), return; end
    stopJogHold(app);
    stepFn(1);
    bg = get(src, 'BackgroundColor');
    set(src, 'BackgroundColor', min(bg + 0.25, 1));     % nut dang nhan sang len
    app.S.jogHold = struct('fn', stepFn, 'src', src, 'bg', bg, 't0', tic, 'tLast', tic);
end
