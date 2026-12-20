# ADC Simulation and Evaluation (MATLAB / Simulink)

Mô phỏng và đánh giá quá trình chuyển đổi tương tự–số (ADC) mức hệ thống bằng MATLAB/Simulink (ET2060).

## Cấu trúc thư mục
- `adc.slx`: Mô hình Simulink chính (`Butterworth_Filter`, `Ideal_ADC`, `FFT_Scope`, `Model Workspace`).
- `scripts/`: Các script chạy mô phỏng thu thập dữ liệu (`run_T0.m`, `run_E1.m` – `run_E4.m`) và hàm dùng chung (`reset_adc.m`, `sampling_adc.m`).
- `scripts/plot/`: Các script vẽ đồ thị chuẩn IEEE (`600 DPI`, `.tif`): `T0_plot.m`, `E1_plot.m` – `E4_plot.m`.
- `data/`: Dữ liệu đo đạc `.csv` và `.mat`.
- `figures/`: Đồ thị kết quả xuất ra (`.tif` 600 DPI), script chuyển đổi `tif_to_png.m` và ảnh `.png` trong `figures/png/`.
- `report/`: Mã nguồn LaTeX và báo cáo PDF (đang cập nhật).
- `archives/`: Lưu trữ các script và kết quả cũ (được bỏ qua trong `.gitignore`).

## Nội dung thí nghiệm
- **T0**: Kiểm chứng mô hình Baseline (`8-bit`, `10 kHz`, sai số lượng tử $\le \Delta/2$).
- **E1**: Bẫy lấy mẫu (alias ẩn từ nhiễu ngoài băng, bẫy pha $f_s = 2f_0$, lấy mẫu đồng bộ vs không đồng bộ).
- **E2**: Ảnh hưởng của số bit $N$ và sự bão hòa `ENOB` khi có nhiễu nền ($10\text{ mV}_{\text{RMS}}$, `noisePower` = $10^{-9}$).
- **E3**: Tối ưu dải động (mất độ phân giải ở biên độ nhỏ vs clipping và méo hài ở biên độ lớn).
- **E4**: Đánh đổi thiết kế bộ lọc chống chồng phổ (lọc gắt gây trễ pha/suy hao vs oversampling).

## Hướng dẫn chạy nhanh
1. Mở MATLAB, đặt Current Folder tại thư mục gốc của project.
2. Chạy các file trong `scripts/` theo thứ tự `run_T0` $\rightarrow$ `run_E4` để sinh dữ liệu vào `data/`.
3. Chạy các file trong `scripts/plot/` (`T0_plot`, `E1_plot` $\rightarrow$ `E4_plot`) để xuất hình `.tif` vào `figures/`.
4. *(Tùy chọn)* Chạy `figures/tif_to_png.m` từ thư mục gốc để chuyển các file `.tif` sang `.png` trong `figures/png/`.