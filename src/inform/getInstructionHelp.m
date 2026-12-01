function H = getInstructionHelp()
% GETINSTRUCTIONHELP  Bang tra cuu tap lenh INFORM III duoc mo phong ho tro.
%   H(k).name    - ten hien thi trong tab HUONG DAN
%   H(k).match   - regexp nhan dang lenh (ap dung cho dong da UPPER + strtrim)
%   H(k).syntax  - cu phap dung
%   H(k).desc    - giai thich (cell, moi phan tu 1 doan)
%   H(k).example - 1 dong vi du hop le (dung cho nut CHEN VI DU)
%   Thu tu co y nghia: lenh dac biet (EXTA=, SETE...) dung truoc lenh chung (MOVJ, SET...).
%
%   Xem them: findInstrHelp, syntaxHint, getHelpTopics

    outN = getOutputNames();
    inN = getInputNames();
    outList = strjoin(arrayfun(@(n) sprintf('OT#%d %s', n, outN{n}), 1:numel(outN), 'UniformOutput', false), ', ');
    inList = strjoin(arrayfun(@(n) sprintf('IN#%d %s', n, inN{n}), 1:numel(inN), 'UniformOutput', false), ', ');
    condTxt = 'Dieu kien: IN#(n)=ON|OFF, OT#(n)=ON|OFF hoac so sanh thanh ghi (I001>=5, R002<1.5, B000=1; toan tu = == <> != < > <= >=).';

    H = struct('name', {}, 'match', {}, 'syntax', {}, 'desc', {}, 'example', {});

    H(end+1) = mk('EXTA= (ban xoay Truc A)', '^(MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A)', ...
        'EXTA=<goc deg> [VJ=<1..100>]   (hoac MOVJ EXTA=<goc>)', {
        'Xoay ban xoay Truc A (truc ngoai) toi goc TUYET DOI, pham vi -180..180 deg.'
        'VJ = % toc do toi da cua truc, mac dinh 50.'
        }, 'EXTA=90.0 VJ=50.00');

    H(end+1) = mk('MOVJ (noi suy khop)', '^MOVJ\>', ...
        'MOVJ <C00000 | P000 | X=.. Y=.. Z=.. | J1=..> VJ=<1..100> [PL=n] [UNTIL IN#(n)=ON]', {
        'Di chuyen NOI SUY KHOP: 6 khop chay dong thoi va cung den dich, TCP di theo duong cong. Nhanh nhat - dung de di chuyen tu do / toi diem tiep can.'
        'VJ = % toc do khop toi da (1..100). Bo trong -> VJ=25.'
        'Diem dich: bien C (6 goc khop, deg), bien P (X Y Z mm, Rx Ry Rz deg), hoac ghi truc tiep X=200 Y=0 Z=100 / J1=30 J2=10 (truc khong ghi giu nguyen gia tri hien tai).'
        'Toc do thuc te: TEACH nhan he so SPD (INCH 10% .. HIGH 100%), PLAY nhan OVR.'
        'UNTIL IN#(n)=ON: dung chuyen dong ngay khi dieu kien dung.'
        'PL (do muot) duoc chap nhan nhung chua mo phong: robot luon dung dung tai diem.'
        }, 'MOVJ C00000 VJ=50.00');

    H(end+1) = mk('MOVL (di thang)', '^MOVL\>', ...
        'MOVL <C00000 | P000 | X=.. Y=.. Z=..> V=<mm/s> [PL=n] [UNTIL IN#(n)=ON]', {
        'Di chuyen THANG: TCP di theo duong thang toi dich, huong dau hut doi deu. Dung khi ha xuong gap / dat mau, di vao khe hep.'
        'V = toc do TCP (mm/s). Bo trong -> V=100. Trong TEACH toc do bi gioi han 250 mm/s.'
        'UNTIL IN#(n)=ON: dung chuyen dong ngay khi dieu kien dung (vd ha xuong cho toi khi cam bien bao co mau).'
        }, 'MOVL P000 V=150.0');

    H(end+1) = mk('MOVC (cung tron)', '^MOVC\>', ...
        'MOVC <diem giua> V=..   roi ngay sau:   MOVC <diem cuoi> V=..', {
        'Di chuyen theo CUNG TRON qua 3 diem: vi tri hien tai -> diem cua dong MOVC thu nhat -> diem cua dong MOVC ke tiep.'
        'Hai dong MOVC phai dung lien nhau (giua chung chi duoc co ghi chu). MOVC dung mot minh se chay THANG nhu MOVL.'
        'Neu 3 diem thang hang, robot chay thang.'
        }, 'MOVC C00000 V=100.0');

    H(end+1) = mk('IMOV (di chuyen tuong doi)', '^IMOV\>', ...
        'IMOV X=.. Y=.. Z=.. [RX=.. RY=.. RZ=..] V=<mm/s> [TF | UF#(1)]   hoac   IMOV P000 V=..', {
        'Di chuyen THANG mot doan TUONG DOI (mm, deg) so voi vi tri hien tai. Truc khong ghi = 0.'
        'Mac dinh dich theo he WORLD (hoac USER#1 neu job dang o UF#(1)). Them TF de dich theo he TOOL (Z = huong dau hut).'
        'Dang IMOV P000: dung X Y Z cua bien P lam vector dich.'
        }, 'IMOV Z=50.0 V=100.0');

    H(end+1) = mk('SETROBOT (robot cua tu)', '^(SETROBOT|ROBOT)\>', ...
        'SETROBOT <1|2>', {
        'Moi robot co tu dieu khien + Teach Pendant rieng: TU 1 = R1 (+ Truc A), TU 2 = R2. Job chi dieu khien robot cua tu dang chay.'
        'SETROBOT 1 trong job TU 1 (hoac SETROBOT 2 trong job TU 2) chi ghi ro robot; chon robot cua tu kia -> AL2008. Job khong co SETROBOT dung robot cua tu.'
        'Muon R1 va R2 phoi hop: viet 2 job (moi tu 1 job), bat tay qua day I/O OT#9/10 -> IN#10/11 (vd JOB_MAU/VD08_TU1_LIEN_DONG + VD08_TU2_LIEN_DONG).'
        }, 'SETROBOT 1');

    H(end+1) = mk('UF#(0) / UF#(1) (he toa do)', '^(UF#|FRAME\>)', ...
        'UF#(1)   |   UF#(0)        (tuong duong: FRAME USER | FRAME WORLD)', {
        'Chon he toa do cho cac diem P, X=.. Y=.. Z=.. va IMOV phia sau.'
        'UF#(1) = USER#1 (goc va huong dat o tab SETUP), UF#(0) = WORLD.'
        'Bien C (goc khop) khong phu thuoc he toa do.'
        }, 'UF#(1)');

    H(end+1) = mk('DOUT (dau ra so)', '^DOUT\>', ...
        'DOUT OT#(<1..10>) <ON|OFF>', {
        'Bat / tat dau ra so.'
        [outList, '.']
        'Moi tu chi dung duoc dau ra noi vao tu do (OT#1,3,5,8: TU 1; OT#2,4,6: TU 2; OT#7, 9, 10: moi tu co rieng). Dau ra cua tu kia -> AL2007.'
        'OT#9 / OT#10 la day lien dong: noi vao IN#10 / IN#11 cua tu kia.'
        }, 'DOUT OT#(1) ON');

    H(end+1) = mk('PULSE (xung dau ra)', '^PULSE\>', ...
        'PULSE OT#(<1..10>) [T=<giay>]', {
        'Bat dau ra trong T giay roi tu tat. Bo trong T -> 0.30 s.'
        'Vi du cap 1 phoi moi len bang tai 1: PULSE OT#(5).'
        }, 'PULSE OT#(5) T=0.30');

    H(end+1) = mk('WAIT (cho tin hieu)', '^WAIT\>', ...
        'WAIT <dieu kien> [T=<giay>]', {
        'Dung cho den khi dieu kien dung.'
        condTxt
        'NEN LUON CO T= (thoi gian cho toi da): het T ma chua co tin hieu thi job chay tiep - ket hop JUMP ... IF de xu ly loi. Khong co T= ma tin hieu khong den -> job cho mai.'
        [inList, '.']
        'Dau vao noi vao tu: IN#1,2,4: TU 1; IN#3,5,6,8,9: TU 2; IN#7 (cua an toan), IN#10/11 (= OT#9/10 cua tu kia): ca 2 tu.'
        }, 'WAIT IN#(1)=ON T=5.00');

    H(end+1) = mk('DIN (doc dau vao)', '^DIN\>', ...
        'DIN B<nnn> IN#(<1..11>)', {
        'Doc trang thai dau vao IN#(n) vao bien byte B (1 = ON, 0 = OFF).'
        }, 'DIN B001 IN#(4)');

    H(end+1) = mk('TIMER (cho thoi gian)', '^TIMER\>', ...
        'TIMER T=<giay>', {
        'Dung cho T giay (theo dong ho mo phong).'
        }, 'TIMER T=0.50');

    H(end+1) = mk('SETE / GETE (thanh phan bien P)', '^(SETE|GETE)\>', ...
        'SETE P<nnn>(<1..6>) <so | bien>   |   GETE <bien> P<nnn>(<1..6>)', {
        'Ghi / doc 1 thanh phan cua bien P: 1 = X, 2 = Y, 3 = Z (mm), 4..6 = Rx Ry Rz (deg).'
        'Ket hop SFTON de tinh do dich bang thanh ghi (vd dat mau vao nhieu o khay).'
        }, 'SETE P010(1) 40');

    H(end+1) = mk('SET / ADD / SUB / MUL / DIV (thanh ghi)', '^(SET|ADD|SUB|MUL|DIV)\>', ...
        '<SET|ADD|SUB|MUL|DIV> <bien> <so | bien>', {
        'Phep toan tren thanh ghi: I000..I099 so nguyen, B000..B099 byte, R000..R099 so thuc.'
        'SET I001 5 -> I001 = 5;  ADD I001 I002 -> I001 = I001 + I002.'
        'DIV voi bien I / B lay phan nguyen. Chia cho 0 -> AL2005.'
        'Xem va gan gia tri bang tay o tab BIEN.'
        }, 'ADD I001 1');

    H(end+1) = mk('INC / DEC', '^(INC|DEC)\>', ...
        '<INC|DEC> <bien>', {
        'Tang / giam bien 1 don vi (vd dem so mau da gap).'
        }, 'INC I000');

    H(end+1) = mk('*NHAN / JUMP (re nhanh, vong lap)', '^(\*|JUMP\>)', ...
        '*NHAN   |   JUMP *NHAN [IF <dieu kien>]', {
        'Dong bat dau bang * la nhan (danh dau vi tri, khong thuc thi).'
        'JUMP nhay toi nhan. Co IF thi chi nhay khi dieu kien dung -> tao vong lap / re nhanh.'
        condTxt
        'Vong lap 3 lan:  SET I001 0  /  *VONG  /  ...  /  INC I001  /  JUMP *VONG IF I001<3'
        }, 'JUMP *VONG IF I001<3');

    H(end+1) = mk('CALL / RET (job con)', '^(CALL|RET)\>', ...
        'CALL JOB:<TEN> [IF <dieu kien>]   |   RET [IF <dieu kien>]', {
        'Goi job con: file <TEN>.JBI cung thu muc job (hoac job co san LAB_HOME - dua robot cua tu ve Home).'
        'Job con chay tren cung tu, cung robot voi job goi. Chay toi RET / END thi quay lai dong ngay sau CALL. Long nhau toi da 8 cap.'
        }, 'CALL JOB:LAB_HOME');

    H(end+1) = mk('PSTART / PWAIT (da nhiem trong 1 tu)', '^(PSTART|PWAIT)\>', ...
        'PSTART JOB:<TEN> SUB1|SUB2   |   PWAIT SUB1|SUB2', {
        'PSTART: chay job <TEN> tren task con SUBn cua CUNG TU, SONG SONG voi job chinh (job chinh chay tiep ngay dong sau).'
        'Trong mo phong dung o TU 1: job chinh di chuyen R1, task con quay Truc A (truc ngoai) cung luc. Task con khong dieu khien duoc R2 (R2 thuoc TU 2).'
        'Task con co con tro, CALL, UF#, SFTON rieng. PWAIT SUBn: job chinh cho task con chay toi END. Job chinh toi END cung tu cho moi task con xong.'
        'Dong bo giua cac task CUNG TU bang bien B / I (dung chung trong tu): task nay SET B001 1, task kia WAIT B001=1 roi SET B001 0.'
        'Moi truc chi do 1 task dieu khien tai 1 thoi diem (AL4004). Chi chay o PLAY; TEACH/FWD bo qua PSTART.'
        'Vi du: job mau LAB_WORKCELL_AUTO (R1) + LAB_TRUCA_SUB (Truc A, SUB1); JOB_MAU/VD10_PSTART_TRUCA.'
        }, 'PSTART JOB:LAB_TRUCA_SUB SUB1');

    H(end+1) = mk('PAUSE (tam dung)', '^PAUSE\>', ...
        'PAUSE [IF <dieu kien>]', {
        'Tam dung chuong trinh. Nhan START (PLAY) hoac FWD (TEACH) de chay tiep.'
        }, 'PAUSE IF IN#(8)=OFF');

    H(end+1) = mk('MSG (thong bao)', '^MSG\>', ...
        'MSG "<noi dung>"', {
        'Hien thong bao tren LCD va ghi vao tab ALARM / LOG.'
        }, 'MSG "Kiem tra cam bien IN#1"');

    H(end+1) = mk('SFTON / SFTOFF (dich song song)', '^SFT(ON|OFF)\>', ...
        'SFTON P<nnn> [UF#(1)]   ...   SFTOFF', {
        'Moi diem di chuyen sau SFTON duoc cong them vector X Y Z (mm) cua bien P. SFTOFF tat dich.'
        'Dung de lap lai cung 1 quy dao o nhieu vi tri (vd cac o khay).'
        }, 'SFTON P010');

    H(end+1) = mk('NOP / END', '^(NOP|END)$', ...
        'NOP  (dong 0000)   ...   END  (dong cuoi)', {
        'Phan lenh cua job luon bat dau bang NOP va ket thuc bang END.'
        'Toi END: 1 CYCLE thi dung, AUTO thi chay lai tu dau.'
        }, 'NOP');

    H(end+1) = mk('Ghi chu ''', '^''', ...
        '''<noi dung ghi chu>', {
        'Dong bat dau bang dau nhay don la ghi chu, khong thuc thi. Nen ghi chu tung buoc cua job.'
        }, ''' Gap mau tu bang tai 1');
end

function h = mk(name, match, syntax, desc, example)
    h = struct('name', name, 'match', match, 'syntax', syntax, 'desc', {desc}, 'example', example);
end
