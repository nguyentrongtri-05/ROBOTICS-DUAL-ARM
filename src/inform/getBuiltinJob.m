function lines = getBuiltinJob(name)
    % Thu vien job con co san (dung khi khong tim thay file .JBI cung ten)
    switch upper(name)
        case 'LAB_HOME_ALL'
            lines = {
                '/JOB'
                '//NAME LAB_HOME_ALL'
                '//POS'
                'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
                '//INST'
                'NOP'
                'SETROBOT 1'
                'MOVJ C00000 VJ=50.00'
                'SETROBOT 2'
                'MOVJ C00000 VJ=50.00'
                'SETROBOT 1'
                'RET'
                'END'
            };
        otherwise
            lines = {};
    end
end
