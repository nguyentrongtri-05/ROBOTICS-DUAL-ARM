# Thư viện job mẫu (JOB_MAU)

Các job theo bố trí hiện tại: 1 băng tải chung, R1 và R2 đối diện nhau và cùng quay lưng về băng tải, 4 khay, May PT có 2 đầu vào.
Job xếp theo 4 bậc, **từ một robot lẻ lên cả phòng**. Mỗi bậc chỉ thêm một ý mới so với bậc trước.

Cách chạy: tab JOB INFORM → **LOAD .JBI** trên **đúng pendant** (job R1 → TP TỦ 1, job R2 → TP TỦ 2) → **CHECK** → **CON TRO -> 0000** → **FWD** từng bước → **PLAY / 1 CYCLE / START**.

## Bậc 1 – Một robot, chuyển động (không I/O)

| Job | Tủ | Nội dung |
|---|---|---|
| `VD01_R1_DI_CHUYEN` | 1 | MOVJ / MOVL / IMOV: HOME → trạm 1 → ô 0 khay trạm xếp 1 → HOME |
| `VD02_R2_DI_CHUYEN` | 2 | Như VD01 cho R2. Chỉ dùng TP TỦ 2, TỦ 1 để TEACH. Về HOME phải đi qua phía trên trạm 2 |
| `VD03_VONG_LAP` | 1 | Hình vuông lặp 3 lần: SET / INC / JUMP … IF |
| `VD04_MOVC_CUNG_TRON` | 1 | Đường tròn bằng 2 cung MOVC |
| `VD05_USER_FRAME` | 1 | Hình chữ nhật theo USER#1 (mặc định X=−250 Y=−20 Z=0 Rz=30). Đổi USER#1 ở tab SETUP thì hình đi theo |
| `VD06_SFTON_LUOI_KHAY` | 1 | Chạm lần lượt mọi ô khay. Chỉ dạy ô 0, các ô khác tính từ số ô / số cột / bước ô (I010, I011, R010, R011) |
| `VD07_KY_DI_MOVL` / `VD07_KY_DI_MOVJ` | 1 | MOVL qua gần điểm kỳ dị cổ tay → **AL3003** (cố ý); cùng 2 điểm đi bằng MOVJ → chạy được |

## Bậc 2 – Một robot + cảm biến / thiết bị

| Job | Tủ | Nội dung |
|---|---|---|
| `VD08_R1_GAP_DAT` | 1 | Cấp 1 phôi (PULSE OT#5), chặn trạm 1 (OT#4), chờ IN#1, đọc mã vạch (DIN IN#9), hút và kiểm tra IN#2. Mã tốt → khay, mã lỗi → thùng loại. Có nhánh xử lý lỗi |
| `VD09_R1_DOI_KHAY` | 1 | Đổi khay với May PT: chờ IN#8, khay trạm xếp 1 → đầu vào 1, PULSE OT#6, lấy khay rỗng ở cửa ra 1 |
| `VD10_R2_DOI_KHAY` | 2 | Như VD09 cho R2 (OT#2, IN#3, OT#8). Mang khay sát May PT phải dùng MOVL |

Bậc 2 viết "phẳng" (không job con) để thấy đủ các bước. Bậc 3 đóng gói đúng các bước này thành job kỹ năng.

## Bậc 3 – Job con (kỹ năng) và ghép job con

| Job | Nội dung |
|---|---|
| `VD11_CALL_JOB_CON` + `VD11_CHAM_DIEM` | CALL / RET đơn giản, gọi thêm job có sẵn `LAB_HOME` |
| `KN_R1_GAP_TRAM1` | R1: bật chặn, chờ phôi ở trạm 1 (hoặc hết lô), đọc mã, hút. Có chia phôi cho R2 nếu `B023 = 1` |
| `KN_R1_DAT_KHAY` | R1: đặt vào ô `I002` khay trạm xếp 1, rồi `I002 + 1`, `I003 + 1` |
| `KN_R1_BO_THUNG` | R1: bỏ vào thùng loại 1, `I001 + 1` |
| `KN_R1_DOI_KHAY` | R1: đổi khay với đầu vào 1 May PT, `I002 = 0` |
| `KN_R2_GAP_TRAM2`, `KN_R2_DAT_KHAY`, `KN_R2_BO_THUNG`, `KN_R2_DOI_KHAY` | Tương tự cho R2 (TỦ 2) |
| `VD12_R1_TRAM_DON` | R1 **chạy một mình cả lô**, job chính chỉ gồm vài dòng CALL |

Job chính của `VD12_R1_TRAM_DON`:

```
*CYCLE
CALL JOB:KN_R1_DOI_KHAY IF I002>=I010
CALL JOB:KN_R1_GAP_TRAM1
JUMP *FIN IF B020=0
CALL JOB:KN_R1_DAT_KHAY IF B021=1
CALL JOB:KN_R1_BO_THUNG IF B021=0
JUMP *CYCLE
```

## Bậc 4 – Phối hợp

| Job (TỦ 2 + TỦ 1) | Nội dung |
|---|---|
| `VD13_TU2_LIEN_DONG` + `VD13_TU1_LIEN_DONG` | Hai tủ bắt tay 4 bước qua dây OT#9 → IN#10 |
| `VD14_TU2_R2_TRAM2` + `VD14_TU1_BANGTAI` | R2 chạy một mình cả lô. Băng tải, chặn trạm 1 và cấp phôi thuộc TỦ 1, nên TỦ 1 chạy một job chỉ có I/O (R1 đứng yên) |
| `VD15_PSTART_CAPPHOI` + `VD15_CAPPHOI_SUB` | Đa nhiệm trong TỦ 1: task con lo băng tải + cấp phôi, R1 gắp. Bắt tay bằng `B010` |
| `VD14_TU2_R2_TRAM2` + `VD16_TU1_TOAN_PHONG` | **Cả phòng** ghép từ kỹ năng, cùng chức năng với `LAB_WORKCELL_AUTO`. Job TỦ 2 **giữ nguyên** như VD14 |

Chạy cặp: nạp job TỦ 2 trên TP TỦ 2 → PLAY + START (chạy nền), rồi nạp job TỦ 1 trên TP TỦ 1 → PLAY + START.

Đi từ VD12 lên VD16, TỦ 1 chỉ đổi 3 chỗ:

1. `SET B023 1`: kỹ năng gắp sẽ chia phôi cho R2.
2. Hạ chặn trạm 1 trước khi đổi khay, để R2 nhận phôi trong lúc R1 bận.
3. Liên động đầu / cuối lô với TỦ 2 (OT#10 ↔ IN#11).

## Quy ước của thư viện kỹ năng

CALL trong mô phỏng chưa có tham số và biến cục bộ: job con dùng **chung** thanh ghi I/B/R và biến P với job gọi trong cùng tủ. Vì vậy cần các quy ước sau:

| Loại | Biến | Ý nghĩa |
|---|---|---|
| Vào | `B023` | 1 = R1 chia phôi cho R2 (gắp xong, trạm 2 trống thì hạ chặn); 0 = R1 làm một mình |
| Ra | `B020` | 1 = đã hút phôi; 0 = hết lô (IN#12) |
| Ra | `B021` | Kết quả mã vạch của phôi vừa gắp: 1 tốt, 0 lỗi |
| Trạng thái | `I001` / `I002` / `I003` | Số mẫu loại / ô khay tiếp theo / số mẫu tốt |
| Sản xuất | `I010` / `I011` / `R010` / `R011` | Số ô, số cột, bước ô X / Y (mm), do tab SAN XUAT ghi trước mỗi START |
| Tạm của kỹ năng | `I024`–`I026`, `R024`–`R025` | Job chính không dùng |
| Điểm | `P000`–`P049` | Job chính |
| Điểm | `P100`–`P120` / `P150`–`P170` | Kỹ năng R1 / kỹ năng R2 |

- Mỗi lần CALL, các điểm P của job con được nạp vào bảng P của tủ. Hai job dùng cùng số P sẽ ghi đè nhau, nên phải giữ đúng vùng số.
- Muốn dạy lại một điểm của kỹ năng, mở chính job kỹ năng đó, MODIFY điểm rồi lưu (SAVE .JBI). Mọi job gọi kỹ năng sẽ dùng điểm mới.
- Lỗi trong kỹ năng (10–20 s không có phôi, hút không được, May PT chưa sẵn sàng): bật đèn OT#7, hiện MSG rồi **PAUSE**. Sửa xong nhấn START để thử lại.
- Job con phải nằm cùng thư mục với job gọi. Chương trình tìm job con trong thư mục của job vừa mở.

## Số đo tham khảo

OVR 100, lô 30 phôi = 24 tốt + 6 loại, không alarm:

| Job | Thời gian |
|---|---|
| `VD12_R1_TRAM_DON` (R1 một mình) | ~59 s |
| `VD14` (R2 một mình) | ~58 s |
| `VD16` (cả phòng) | ~36 s |
