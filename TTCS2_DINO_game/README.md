# Game Dino VGA trên FPGA Arty A7-35T

**FPGA · VHDL · VGA**

Đồ án hiện thực trò chơi Dino bằng VHDL trên kit Digilent Arty A7-35T. Hình ảnh được tạo trực tiếp trong phần cứng và xuất qua các tín hiệu VGA; người chơi nhảy hoặc cúi để tránh chướng ngại vật, đồng thời tích lũy điểm khi vượt qua chúng.

Sinh viên: Bùi Văn Minh Quang — MSSV: DT070237
Lớp: L02
Giảng viên hướng dẫn: Nguyễn Thanh Ngọc

Video sản phẩm:
 https://drive.google.com/drive/folders/1uPEAaWspu1_M4dbVEFVYcHiDg14k2tZO?hl=vi
## Chức năng

- Máy trạng thái trò chơi gồm `READY`, `PLAYING` và `GAME_OVER`; nút Start bắt đầu hoặc chơi lại, nút Reset đưa hệ thống về trạng thái ban đầu.
- Dino nhảy theo quỹ đạo cập nhật theo từng khung hình và cúi khi giữ nút; không thể bắt đầu nhảy khi đang cúi.
- Sinh và di chuyển xương rồng nhỏ, xương rồng lớn, cặp xương rồng hoặc chim bay. Tốc độ chướng ngại vật tăng theo thời gian chơi.
- Phát hiện va chạm theo vùng bao hình chữ nhật và tăng điểm mỗi khi Dino vượt qua một chướng ngại vật.
- Tạo tín hiệu VGA 640×480 với đồng bộ ngang/dọc tích cực mức thấp. Mạch chia clock 100 MHz thành pixel enable 25 MHz; các hình vẽ và điểm được dựng bằng logic VHDL.
- Đầu ra màu hiện tại bật đồng thời cả ba kênh RGB khi pixel thuộc đối tượng, tạo hình đơn sắc sáng trên nền tối.

## Phần cứng và điều khiển

Thiết kế nhắm tới kit **Digilent Arty A7-35T** có clock 100 MHz và màn hình/thiết bị nhận tín hiệu VGA. Tệp gán chân là [`constrains/arty_a7_template.xdc`](constrains/arty_a7_template.xdc); kiểm tra lại sơ đồ kết nối VGA thực tế và chân cắm trước khi nạp bitstream.

| Nút trên kit | Cổng RTL | Chức năng |
| --- | --- | --- |
| BTN C | `btnC` | Reset hệ thống |
| BTN U | `btnU` | Nhảy; phát hiện cạnh nhấn |
| BTN L | `btnL` | Cúi khi giữ nút |
| BTN D | `btnD` | Bắt đầu hoặc chơi lại; phát hiện cạnh nhấn |

Các cổng video ở top-level là `vga_hsync`, `vga_vsync`, `vga_r[3:0]`, `vga_g[3:0]` và `vga_b[3:0]`.

## Kiến trúc

`rtl/dino_top.vhd` kết nối các khối chính:

| Module | Vai trò |
| --- | --- |
| `vga_controller` | Chia clock, đếm tọa độ pixel, tạo vùng hiển thị và xung đồng bộ VGA |
| `input_controller` | Đồng bộ nút nhấn; tạo xung Start/Nhảy và tín hiệu giữ Cúi |
| `game_controller` | Điều khiển trạng thái READY, PLAYING, GAME_OVER |
| `dino_controller` | Cập nhật vị trí Dino theo khung hình và trạng thái cúi |
| `obstacle_controller` | Di chuyển, chọn loại, tạo khoảng cách chướng ngại vật và báo vượt qua |
| `collision_detector` | Kiểm tra va chạm giữa Dino và chướng ngại vật |
| `score_counter` | Cộng điểm khi vượt chướng ngại vật và xóa điểm khi bắt đầu lại |
| `graphics_renderer` | Vẽ mặt đất, Dino, chướng ngại vật, điểm và chữ GAME OVER |

## Cấu trúc repository

| Thư mục/tệp | Nội dung |
| --- | --- |
| `rtl/` | Các module thiết kế VHDL và top-level `dino_top` |
| `testbench/` | Testbench cho các khối điều khiển, va chạm, hiển thị và top-level |
| `constrains/arty_a7_template.xdc` | Clock constraint và gán chân I/O cho Arty A7-35T |
| `Bao_cao/BcaoDetaiGameDino.pdf` | Báo cáo đồ án dạng PDF |


## Báo cáo

- [Báo cáo đồ án Dino — trang file trên GitHub](https://github.com/MQuang2k5KMA/TTCS2/blob/main/TTCS2_DINO_game/Bao_cao/BcaoDetaiGameDino.pdf)
- [Tải trực tiếp báo cáo PDF](https://github.com/MQuang2k5KMA/TTCS2/raw/refs/heads/main/TTCS2_DINO_game/Bao_cao/BcaoDetaiGameDino.pdf)

