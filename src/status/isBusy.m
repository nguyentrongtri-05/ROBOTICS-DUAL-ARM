function b = isBusy(app)
% ISBUSY  Tu dieu khien dang hien tren pendant dang chay (job chinh, FWD/BWD, jog, hoac job
%   chay nen cua tu 2) -> khoa sua job / jog / doi che do.
    b = app.S.running || app.S.busy || cabRunning(app, app.S.viewCab);
end
