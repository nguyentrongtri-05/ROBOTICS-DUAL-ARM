function onHold(app, ~, ~)
    if isBusy(app)
        app.S.holdReq = true;
        showStatus(app, '[HOLD] Dang dung robot...', 'warn');
    else
        showStatus(app, '[HOLD] Robot dang dung.', 'ok');
    end
end
