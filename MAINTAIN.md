# MAINTAIN.md — Sổ tay bảo trì Repo `ADC-Simulink-Evaluation`

Tài liệu này tổng hợp toàn bộ quy ước kỹ thuật, cấu trúc thư mục, quy chuẩn đồ thị IEEE, cách bảo trì mô hình Simulink và quy trình Git/GitHub cho project **ET2060 — Mô phỏng và đánh giá ADC bằng MATLAB/Simulink**.

---

## 1. Cấu trúc thư mục & Quy tắc lưu file

```text
Project_SS/
├── .gitattributes          # Đánh dấu các file nhị phân (.slx, .mat, .tif, .png, .pdf)
├── .gitignore              # Chặn file cache Simulink, backup MATLAB, rác LaTeX, archives/
├── README.md               # Giới thiệu tổng quan repo trên GitHub
├── MAINTAIN.md             # Sổ tay bảo trì (file này)
├── adc.slx                 # Mô hình Simulink chính (DUY NHẤT 1 bản chính)
├── scripts/
│   ├── reset_adc.m         # Đưa 17 biến Model Workspace về Baseline
│   ├── sampling_adc.m      # Chạy sim('adc') & rút sạch t, x, q, code
│   ├── run_T0.m            # Kiểm chứng Baseline (assert sai số <= Delta/2)
│   ├── run_E1.m .. run_E4.m # Thu thập số liệu 4 thí nghiệm
│   └── plot/               # Script vẽ đồ thị chuẩn IEEE (T0_plot.m, E1_plot.m .. E4_plot.m)
├── data/                   # Dữ liệu đầu ra (.csv, .mat) — dung lượng nhỏ, CÓ commit
├── figures/                # Hình chuẩn IEEE 600 DPI (.tif) — CÓ commit
│   ├── tif_to_png.m        # Chuyển các file .tif sang .png lossless
│   └── png/                # Bản PNG lossless dùng cho LaTeX / xem trên web
├── report/                 # Mã nguồn LaTeX (.tex) và PDF báo cáo cuối
└── archives/               # Đồ cũ backup trên máy (BỊ .gitignore bỏ qua)
```

**Không được commit các file sau** (đã chặn sẵn trong `.gitignore`):
- Cache/backup Simulink & MATLAB: `slprj/`, `*.slxc`, `*.autosave`, `*.asv`, `*.m~`.
- File tạm khi biên dịch LaTeX: `*.aux`, `*.log`, `*.out`, `*.toc`, `*.fls`, `*.fdb_latexmk`, `*.synctex.gz`.
- Thư mục cũ: `archives/`, `_archive/`.

---

## 2. Quy tắc bảo trì mô hình Simulink (`adc.slx`)

1. **Biến nằm trong `Model Workspace` (17 biến chuẩn):**
   `Amp1`, `Amp2`, `K_samples`, `N`, `Vbias`, `Vmax`, `Vmin`, `f1`, `f2`, `fc`, `filterOn`, `filterOrder`, `fs`, `n_fft`, `noisePower`, `noiseTs`, `phi1`.
   - ⚠️ **Lưu ý:** Đổi biến ở Command Window (Base Workspace) **không ghi đè được** Model Workspace. Phải dùng:
     ```matlab
     hws = get_param('adc', 'ModelWorkspace');
     hws.assignin('N', 12);
     ```
2. **Kiểm tra cấu hình Mask & Khối quan trọng (không được hardcode số):**
   - `Sine1`: `Frequency = 2*pi*f1`, `Bias = Vbias`, `Amplitude = Amp1`, **`Phase = phi1`** (bắt buộc để `E1b` chạy đúng).
   - `Sine2`: `Frequency = 2*pi*f2`, `Bias = 0`, `Amplitude = Amp2`.
   - `InputNoise` (Band-Limited White Noise): `Noise power = noisePower`, `Sample time = noiseTs`.
     - Công thức độ lệch chuẩn: $\sigma = \sqrt{\text{noisePower} / \text{noiseTs}}$ (ví dụ `1e-9 / 1e-5` $\Rightarrow \sigma = 10\text{ mV}_{\text{RMS}}$).
   - `Butterworth_Filter`: `filterOn` (`0` = Bypass, `1` = ON), `fc` (không điền số cứng `3000`), `filterOrder`.
   - `Ideal_ADC`: Code Initialization nằm **bên trong Mask** (`Internal`), **không** link file ngoài (`adc.ideal_adc`). Bên trong:
     - `Sampler` (ZOH): `Sample time = Ts` (`1/fs`), tuyệt đối không để `0` hay `-1`.
     - `Scale`: `1/Delta`, `CodeLimit`: `[0, L-1]`, `ToVolts`: `Delta`.
   - `To Workspace` (`outadc_x`, `outadc_q`, `outadc_code`): `Sample time = -1` (kế thừa từ ZOH), `Decimation = 1`, `Save format = Timeseries`.
3. **Luôn nhấn `Ctrl + S` trong Simulink** trước khi `git commit` (`.autosave` không được Git lưu).

---

## 3. Quy trình chạy tái tạo dữ liệu & hình vẽ

Khi thay đổi bất kỳ thông số nào trong `adc.slx` hoặc `scripts/run_*.m`, chạy lại theo đúng thứ tự:

1. **Chạy kiểm chứng trước:** `scripts/run_T0.m`
   - Phải in ra `PASS T0: MaxErr = 0.006445 V <= Delta/2 = 0.006445 V`.
   - Nếu `T0` fail thì **dừng ngay**, không chạy E1–E4.
2. **Thu thập dữ liệu:** `run_E1` $\rightarrow$ `run_E2` $\rightarrow$ `run_E3` $\rightarrow$ `run_E4`.
   - Kiểm tra dữ liệu mới đã ghi vào đúng `data/`.
3. **Vẽ đồ thị chuẩn IEEE:** chạy các file trong `scripts/plot/` (`T0_plot` $\rightarrow$ `E1_plot` $\rightarrow$ `E2_plot` $\rightarrow$ `E3_plot` $\rightarrow$ `E4_plot`).
   - Đảm bảo Current Folder của MATLAB đang đứng ở `Project_SS/`.
4. **Xuất bản PNG xem trước / dùng cho LaTeX:** chạy `figures/tif_to_png.m` từ thư mục gốc để cập nhật `figures/png/*.png`.
5. **Tự kiểm tra bằng mắt** toàn bộ ảnh vừa xuất xem có đè legend, đè chữ hay cắt cột không rồi mới commit.

---

## 4. Chuẩn đồ thị IEEE (Bắt buộc giữ đồng bộ khi sửa/thêm hình)

- **Giao diện sáng (bắt buộc với MATLAB Dark Mode):**
  ```matlab
  if isprop(fig, 'Theme'), fig.Theme = 'light'; end
  set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
           'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, ...
           'GridLineStyle', ':', 'GridAlpha', 0.4);
  lgd = legend(...);
  set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
  ```
- **Màu sắc:** Đen–Trắng / Grayscale (`'k'`, `[0.2..0.85]`). Phân biệt đường bằng kiểu nét (`-`, `--`, `:`) và marker đặc/rỗng (`'o'`, `'s'`, `'^'`). Với `yyaxis`, bắt buộc ép `ax.YAxis(1).Color = 'k'; ax.YAxis(2).Color = 'k';`.
- **Chữ & Nét:** Font `Times New Roman` (`9–11 pt`, không nhỏ hơn `8 pt`), `LineWidth >= 0.8–1.4 pt`, nhãn tiếng Anh dạng `Quantity [Unit]`, ký hiệu thường viết thường (`f`, `t`), **không đặt `title` bên trong ảnh** (tiêu đề nằm ở Caption ngoài hình).
- **Xuất ảnh:**
  - Cho Word / lưu trữ IEEE: `exportgraphics(fig, path, 'Resolution', 600, 'BackgroundColor', 'w')` (`.tif`).
  - Cho LaTeX chất lượng vector vô cực: đổi đuôi `.pdf` và dùng `'ContentType', 'vector'`.
  - *(Tránh `.jpg`/`.bmp`; tránh `.eps` nếu nhãn có dấu tiếng Việt.)*

---

## 5. Quy tắc dàn trang Báo cáo LaTeX (`report/`)

- **Định dạng ảnh:** Dùng **`.png`** (có sẵn ở `figures/png/`) hoặc **`.pdf` vector**. **Không dùng `.tif`** trực tiếp trong `pdflatex`/`xelatex`.
- **Kích thước chèn ảnh chuẩn A4 (vùng viết `16 cm`, chữ `12 pt`):**
  - 7 hình đơn (`FIG0`, `FIG1A`, `FIG1B`, `FIG1C`, `FIG2`, `FIG3A`, `FIG4B`): để **`width=0.82\textwidth` – `0.88\textwidth`**, mỗi hình 1 hàng riêng.
  - 2 hình ghép đôi (`FIG3B`, `FIG4A`): để **`width=\textwidth`**.
  - **Không** ép 2 hình gốc `5.8 inch` cạnh nhau ở `0.49\textwidth` (chữ bị thu nhỏ dưới `6 pt`).
- **Bảng rộng:** Dùng `\small` và bọc `tabular` trong `\resizebox{\textwidth}{!}{...}` để không tràn lề phải.

---

## 6. Quy trình làm việc với Git & GitHub

### Chu trình cập nhật hằng ngày
```bash
git status
git add .
git commit -m "type: short description"
git push
```

### Quy ước tiền tố commit cho dễ tra lịch sử
- `feat:` thêm thí nghiệm mới, biến mới, script mới (ví dụ `feat: add E5 Butterworth order 4 comparison`).
- `fix:` sửa lỗi mô hình Simulink, sửa bug code hoặc sửa đè chữ đồ thị (ví dụ `fix: move FIG1A alias label below legend`).
- `data:` cập nhật lại số liệu chạy trong `data/`.
- `fig:` cập nhật hình trong `figures/`.
- `docs:` cập nhật `README.md`, `MAINTAIN.md`, hoặc báo cáo trong `report/`.

### Quy tắc an toàn với file nhị phân `.slx`
- Git **không tự gộp (auto-merge)** được `adc.slx` nếu 2 nhánh/2 máy cùng sửa song song.
- Trước khi sửa `adc.slx`, luôn chạy `git pull` trước; làm xong lưu + commit + push ngay.
- **Một commit = một thay đổi logic:** Nếu bạn sửa tham số thí nghiệm, hãy commit cả `scripts/run_E*.m` + `data/*` + `figures/*` trong cùng 1 commit để dữ liệu và hình luôn khớp nhau.

---

## 7. Checklist khi muốn thêm thí nghiệm mới (Ví dụ `E5`)

1. Viết `scripts/run_E5.m`: gọi `reset_adc('adc')` trước khi set biến, dùng `sampling_adc`, lưu kết quả vào `data/data_E5.csv` (hoặc `.mat`).
2. Viết `scripts/plot/E5_plot.m`: giữ đúng template Light Mode + B&W + `Times New Roman` + `600 DPI`, xuất `figures/FIG5.tif`.
3. Chạy `figures/tif_to_png.m` từ thư mục gốc để tạo `figures/png/FIG5.png`.
4. Kiểm tra bằng mắt ảnh `FIG5.png` (không đè legend, không cắt trục).
5. Cập nhật mục mô tả `E5` vào `README.md` và chèn vào `report/`.
6. Commit chung tất cả: `git add . && git commit -m "feat: add E5 experiment" && git push`.

---

## 8. Bảng xử lý lỗi nhanh

| Triệu chứng | Nguyên nhân | Cách sửa |
| :--- | :--- | :--- |
| `T0` báo `ENOB ~ 23.6`, `Other @ 21 Hz` | `Ideal_ADC` không nhận `N=8` hoặc `Sampler` để `Sample time = 0/-1` | Kiểm tra lại Mask `Ideal_ADC` (`N, Vmin, Vmax, fs`) và `Sampler = Ts` |
| Warning `adc.ideal_adc does not exist` | Mask đang trỏ file callback ngoài | Vào `Edit Mask -> Code`, bỏ external file, để code `L, Delta, Ts` bên trong |
| `E1b` cả pha `0` và `pi/2` đều ra `0 V` | `Sine1` để cứng `Phase = 0` | Đổi `Phase (rad)` của `Sine1` thành `phi1` |
| Hình MATLAB xuất ra nền đen | MATLAB đang bật Dark Mode | Thêm `if isprop(fig,'Theme'), fig.Theme='light'; end` và `Color='w'` |
| `run_E*.m` lưu file lạc ra thư mục gốc | Quên dùng `dataDir = fullfile(rootDir, 'data')` | Dùng đoạn nhận diện `rootDir` ở đầu mỗi file `scripts/run_E*.m` |
| LaTeX lỗi `Unknown graphics extension: .tif` | LaTeX không nhận `.tif` | Đổi sang `.png` (`figures/png/`) hoặc xuất `.pdf` vector |
| `git status` hiện `slprj/`, `.slxc`, `archives/` | File `.gitignore` bị lưu thành `.gitignore.txt` | Đổi tên bỏ `.txt`, sau đó chạy lại `git status` |

---

## 9. Checklist trước khi nộp bài (Release / Tag)

- [ ] `scripts/run_T0.m` chạy báo `PASS` và `adc.slx` chạy `sim('adc')` **0 Warning**.
- [ ] Tất cả 9 hình (`FIG0`, `FIG1A–C`, `FIG2`, `FIG3A–B`, `FIG4A–B`) khớp với số liệu mới nhất trong `data/`.
- [ ] Đã kiểm tra PDF báo cáo ở zoom 100%: không tràn lề bảng, không đè chữ hình, không lỗi font tiếng Việt.
- [ ] Nếu nén file `.zip` nộp riêng cho trường: **xóa `slprj/`, `*.slxc`, `*.autosave`** khỏi bản `.zip` (tuyệt đối giữ lại `adc.slx`).
- [ ] Đánh dấu phiên bản nộp bài trên GitHub:
  ```bash
  git tag -a v1.0 -m "Final ET2060 BTL submission"
  git push origin main --tags
  ```