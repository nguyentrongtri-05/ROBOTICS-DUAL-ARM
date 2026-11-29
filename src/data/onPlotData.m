function onPlotData(app, ~, ~)
    n = app.S.rec.n;
    if n < 2
        showStatus(app, '[DATA] Chua co du lieu de ve - hay chay job truoc.', 'warn', false);
        return;
    end
    D = app.S.rec.data(1:n, :);
    t = D(:, 1);
    % Bang mau phan loai (dark) da kiem tra CVD - gan theo thu tu co dinh
    pal = double([0x39 0x87 0xE5; 0xD9 0x59 0x26; 0x19 0x9E 0x70; 0xC9 0x85 0x00; 0xD5 0x51 0x81; 0x0C 0xA3 0x0C]) / 255;   % hex literal la uint8 -> ep double
    cSurf = double([0x1A 0x1A 0x19]) / 255;
    cInk = double([0xF0 0xEF 0xEC]) / 255;
    cInk2 = double([0xC3 0xC2 0xB7]) / 255;
    f2 = figure('Name', sprintf('Du lieu mo phong - %s', app.S.jobName), 'NumberTitle', 'off', ...
        'Color', cSurf, 'Units', 'normalized', 'Position', [0.06 0.06 0.84 0.84]);
    tl = tiledlayout(f2, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, sprintf('JOB %s - %d mau, t = %.2f .. %.2f s (dong ho mo phong)', app.S.jobName, n, t(1), t(end)), ...
        'Color', cInk, 'FontWeight', 'bold', 'Interpreter', 'none');
    axs = gobjects(1, 5);
    specs = {4, 'R1 - Goc khop (deg)', app.S.jointNames; 10, 'R2 - Goc khop (deg)', app.S.jointNames; ...
             16, 'R1 - Vi tri TCP (mm, WORLD)', {'X', 'Y', 'Z'}; 19, 'R2 - Vi tri TCP (mm, WORLD)', {'X', 'Y', 'Z'}};
    for k = 1:4
        a = nexttile(tl);
        styleDataAxes(a, cSurf, cInk, cInk2);
        c0 = specs{k, 1};
        names = specs{k, 3};
        for m = 1:numel(names)
            plot(a, t, D(:, c0 + m - 1), 'Color', pal(m, :), 'LineWidth', 1.5);
        end
        title(a, specs{k, 2}, 'Color', cInk);
        legend(a, names, 'TextColor', cInk, 'Color', cSurf, 'EdgeColor', cInk2 * 0.4, 'Location', 'eastoutside');
        axs(k) = a;
    end
    a = nexttile(tl, [1 2]);
    styleDataAxes(a, cSurf, cInk, cInk2);
    hOT = gobjects(1, 8);
    hIN = gobjects(1, 8);
    for k = 1:8
        hOT(k) = stairs(a, t, D(:, 22 + k) * 0.7 + (16 - k), 'Color', pal(1, :), 'LineWidth', 1.5);
        hIN(k) = stairs(a, t, D(:, 30 + k) * 0.7 + (8 - k), 'Color', pal(2, :), 'LineWidth', 1.5);
    end
    yt = 0:15;
    ylab = [arrayfun(@(k) sprintf('IN#%d', k), 8:-1:1, 'UniformOutput', false), ...
            arrayfun(@(k) sprintf('OT#%d', k), 8:-1:1, 'UniformOutput', false)];
    set(a, 'YTick', yt + 0.35, 'YTickLabel', ylab, 'YLim', [-0.3 16]);
    title(a, 'Gian do I/O (muc cao = ON)', 'Color', cInk);
    xlabel(a, 'Thoi gian mo phong (s)', 'Color', cInk2);
    legend(a, [hOT(1), hIN(1)], {'OT# dau ra', 'IN# dau vao'}, 'TextColor', cInk, 'Color', cSurf, ...
        'EdgeColor', cInk2 * 0.4, 'Location', 'eastoutside');
    axs(5) = a;
    xlabel(axs(3), 'Thoi gian mo phong (s)', 'Color', cInk2);
    xlabel(axs(4), 'Thoi gian mo phong (s)', 'Color', cInk2);
    linkaxes(axs, 'x');
    xlim(axs(1), [t(1), max(t(end), t(1) + 0.1)]);
end

function styleDataAxes(a, cSurf, cInk, cInk2) %#ok<INUSD>
    hold(a, 'on');
    grid(a, 'on');
    set(a, 'Color', cSurf, 'XColor', cInk2, 'YColor', cInk2, 'GridColor', cInk2, ...
        'GridAlpha', 0.15, 'Box', 'off', 'FontSize', 9);
end
