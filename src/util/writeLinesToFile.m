function writeLinesToFile(filePath, linesCell)
    fid = fopen(filePath, 'w', 'n', 'UTF-8');
    if fid == -1, return; end
    for i = 1:numel(linesCell)
        fprintf(fid, '%s\r\n', linesCell{i});
    end
    fclose(fid);
end
