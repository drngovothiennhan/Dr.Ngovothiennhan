# PAOS — Audit độc lập: dư thừa, nguy cơ crash, 5 cải tiến, insight UX/AI

Ngày: 13/12/2026. Nguồn: hồ sơ `DANH-GIA-DOC-LAP-PAOS.md` (445 dòng). Chưa có mã nguồn, chưa chạy gì. Nhận định về mã là suy luận từ mô tả, đánh dấu **(cần kiểm)**.

## Kết luận ngắn
- **Làm tốt:** chuẩn Hạt/`.paos` có kiểm mã băm; danh mục công cụ không có hành động nguy hiểm; chuỗi dự phòng (mô hình → luật → trả lời chữ); báo cáo NOT_RUN trung thực.
- **Chưa có bằng chứng:** AI local chưa chứng minh được là đáng tin.
- **Rủi ro lớn nhất:** độ ổn định của bóng chat và dịch vụ nền, vì APK tự cập nhật.
- **Lệch ưu tiên:** công sức dồn vào robot, widget, EXE; giá trị cốt lõi (học YHCT) vẫn "chưa làm".

## 1. Phần dư thừa
- **Ba bản cài đặt bộ não:** Kotlin, JS (`nao.js`), C# (`PaosBrain.cs`). Kế hoạch ban đầu (rủi ro 6) chọn chuẩn JSON dùng chung + giao diện web trong vỏ EXE, nhưng thực tế viết native thứ ba. Dễ lệch nhau dù đã có test 7/7 và 22/22.
- **Ba mô hình định tuyến, bốn lớp định tuyến:** Qwen2.5-1.5B, Qwen3-0.6B, Gemma e4b; cộng luật máy chủ, `VoiceRouter`, `LocalRouter`. Server vẫn quyết định bằng luật.
- **Gemma e4b chỉ ghi nhật ký** nhưng tốn ~6,2 s CPU mỗi lệnh trên máy 4 nhân. Chuyển phần ghi nhật ký ngầm sang mô hình 316 ms.
- **Hai đuôi tệp** `.paos` và `.paos-kynang`, dù `.paos` đã chứa được kỹ năng.
- **"Đoạn" và "Hạt" là một khái niệm** (hồ sơ tự thừa nhận).
- **Tán/Nhánh** là tên trình bày; điện thoại chỉ cần số hạt.
- **Ba bản sao tệp bàn giao**, dễ lệch.
- **Notebook Colab rác:** v1, "Copy of v2".
- **Chưa đối chiếu khớp:** Kho 8543 đoạn so với 5124 + 2280 + 30 + 1085 = 8519 (thiếu 24).

## 2. Nguy cơ crash (xếp theo mức nguy hiểm)
1. **Bóng chat, nguyên nhân chưa chứng minh.** Bóng biến mất khi khung không hiện; 2.15.8 là bản vá theo phỏng đoán. Năm bản (2.15.4–2.15.8) trong một ngày, chưa thử sau bản cuối.
   - Kiến trúc "service giữ View, Activity mượn" có cờ `panelAttached`, hai chế độ cửa sổ, hẹn giờ 160 ms/700 ms, `PanelActivity.current` static: máy trạng thái ngầm, dễ race, rò context, "child already has a parent" **(cần kiểm)**.
   - Lỗi TTS NPE ở 2.15.0 đã lọt tới người dùng.
2. **Dịch vụ nền hỏi liên tục + WakeLock/WifiLock luôn bật.** Nếu loại foreground service là `dataSync`, Android 15+ giới hạn 6 giờ/ngày, quá hạn sẽ crash/ANR **(cần kiểm)**. Hao pin; HyperOS vẫn có thể giết nền.
3. **Suy luận AI cùng tiến trình với bóng chat.** Hết RAM ở lớp native (LiteRT-LM) giết cả bóng, không bắt được bằng try/catch. `AiGate` phân cấp theo tổng RAM, không theo RAM trống lúc Zalo/Facebook đang chạy.
4. **Tự cập nhật không có rollout từng phần**, không crash-loop guard, không báo lỗi tự động; lỗi chỉ biết qua ảnh/clip.
5. **Tìm kiếm/vector trên máy mạnh:** 256 nhánh ≈ 262k hạt; vector 1024 chiều ≈ 512 MiB; bge-m3 (~568M tham số) phải chạy trên máy để nhúng câu hỏi. Đọc không mmap hoặc chạy luồng chính → OOM/ANR **(cần kiểm)**.
6. **Máy chủ:** một VM 4 nhân gánh Ollama nhiều mô hình, cầu nối AI, long-poll `wait=25` mọi thiết bị, tải lên 90 MB/phần. Cần kiểm đường dẫn `ten`, tổng dung lượng, SHA-256 toàn tệp **(cần kiểm)**.

## 3. Số liệu: chưa đủ kết luận
- 21/38 = 55,3% → khoảng tin cậy 95% ≈ 39–71%. Qwen2.5 (60,5%) hơn Qwen3 đúng 2 mẫu: "thấp hơn" chưa có ý nghĩa.
- Test (55–60%) cao hơn val (43–44%) ở cả hai mô hình: hai tập khác phân bố hoặc chưa phân tầng.
- Cả ba mô hình chạm trần ~55–60% → nghi nhãn mơ hồ/nhiễu hơn là thiếu dung lượng. Thiếu: tên 5 nhãn, ma trận nhầm lẫn, độ đúng trên train, baseline luật hiện hành và lớp đa số.
- Nếu nhãn lấy từ đầu ra luật máy chủ, mô hình chỉ đang bắt chước luật ở mức 55%.
- Chưa đo gì cho `@@CC` (gọi công cụ, từ chối an toàn), vốn là vai trò thật của AI local.
- Cổng "hơn Gemini Nano trên Mi 17T Pro" chỉ một máy; Nano chỉ dùng prompt. Cổng đúng hơn: thắng bộ định tuyến hiện hành trên chính máy đó, kèm độ trễ và pin.

## 4. Năm cải tiến đề xuất
1. **Dựng bộ đo trước khi huấn luyện thêm.** 300–500 mẫu (±5% thay vì ±16%), tách theo nguồn, có biến thể giọng nói không dấu/sai chính tả, ma trận nhầm lẫn, so ghép đôi (McNemar), đo sau lượng tử hoá int8. Baseline: luật hiện hành, lớp đa số, encoder nhỏ + hồi quy logistic, Qwen3-0.6B chưa huấn luyện. Chỉ phát hành khi cận dưới khoảng tin cậy ≥ luật hiện hành.
2. **Định tuyến lai thay vì LLM sinh nhãn.** Luật (chính xác cao) → encoder đa ngữ nhỏ (~100M, vector 384 chiều int8) hoặc chấm điểm logit trên 5 token nhãn → hỏi lại người dùng khi độ tin cậy thấp. LLM chỉ cho gọi công cụ và hội thoại. Đo độ đúng theo độ phủ (selective accuracy). Đặt suy luận ở tiến trình riêng (`android:process=":ai"`), nạp theo nhu cầu, tự dỡ khi rảnh.
3. **Kỷ luật ổn định.**
   - Test Robolectric/UI Automator cho vòng đời bóng chat (bắt được lớp lỗi TTS).
   - Một `enum` trạng thái bóng duy nhất thay các cờ rời.
   - Crash-loop guard + chế độ an toàn (tắt bóng sau 2 lần sập lúc khởi động).
   - Nút "Gửi báo lỗi" đọc `ApplicationExitInfo` (API 30+) để biết OOM-kill, ANR hay crash native, không cần adb.
   - Kênh thử (máy bạn, 24 giờ không sập) rồi mới lên ổn định; thêm `rolloutPercent` vào `apk-version.json`.
4. **Chuỗi tin cậy.**
   - Ký Ed25519 cho manifest/danh mục, khoá công khai nhúng trong app, khoá riêng giữ offline (không để trên VM). SHA-256 cùng nguồn chỉ bảo đảm toàn vẹn, không bảo đảm xác thực. Gói từ máy chủ riêng của người dùng: cảnh báo "chưa ký".
   - Chống prompt injection gián tiếp: gỡ `@@CC` khỏi hạt/kỹ năng khi nạp; chỉ phân tích `@@CC` từ đầu ra mô hình **(cần kiểm)**.
   - Thử trích xuất nội dung cá nhân từ trọng số trước khi phát hành (rà văn bản chưa đủ).
   - Chuyển `google-token.json`, `github-recovery-codes.txt`, `*.key` ra ngoài cây làm việc; thêm secret scan trước commit/bundle.
5. **Làm vòng học YHCT trước, không cần LLM; đóng băng phần trang trí.**
   - Hạt → thẻ ghi nhớ lặp lại ngắt quãng (SM-2/FSRS) → trắc nghiệm có trích nguồn và trang.
   - Tìm kiếm BM25 bỏ dấu + bảng bí danh (tên Hán-Việt, tên khoa học, mã huyệt); tên vị thuốc/huyệt hợp khớp từ khoá hơn embedding.
   - Đóng băng robot, Doraemon, widget cho đến khi bóng chat ổn định và có gói Hạt đầu tiên.
   - Hợp nhất ba bản bộ não bằng một bộ test vector chung, hoặc bỏ bản C# và dùng web trong vỏ EXE.

## 5. Insight trải nghiệm và AI hỗ trợ
- **Người học cần nguồn hơn lời hay.** Với mô hình 0.6B, chế độ trích nguyên văn (đoạn gốc + giáo trình + trang) an toàn hơn diễn giải. Câu về liều, kỵ thai, tương tác thuốc: chỉ trích, không sinh. "Không đưa liều riêng" đang mơ hồ vì Dược điển có liều chuẩn; cần quy tắc rõ: trích được, suy diễn thì không.
- **Phản hồi tức thì.** Luật trả lời trong chục mili giây, mô hình là tầng sau; biểu cảm robot "đang nghĩ" che độ trễ.
- **Giọng nói là đầu vào chính.** Bộ test phải gồm câu sai chính tả do nhận dạng giọng nói.
- **Hai quyền nhạy cảm nhất:** đọc thông báo Zalo/Facebook và hiển thị chồng lên app khác. Cần màn giải thích quyền, nhật ký "AI đã đọc gì", công tắc từng app. Nghị định 13/2023 và chính sách Play có thể ảnh hưởng nếu phát hành rộng (cần xác minh pháp lý).
- **Doraemon là nhân vật có bản quyền:** rủi ro pháp lý rõ nhất khi phát hành cho người ngoài.
- **"Mọi máy, kể cả máy yếu" mâu thuẫn với rủi ro 7** của kế hoạch (máy yếu chỉ dùng `VoiceRouter`). Nên nói thẳng theo cấp máy.

## 6. Mâu thuẫn trong hồ sơ (sửa trước khi gửi người ngoài)
- Mã Colab: đã thu hồi (dòng 78) nhưng vẫn còn hiệu lực (dòng 25, 90).
- Lỗi litert-torch: "xung đột phiên bản" (dòng 90) so với "thiếu wheel aarch64" (dòng 15, 24).
- Mục (d) lặp lại: vừa "đang tạm dừng" vừa "đã chạy".
- Mục 3 còn ghi 2.15.1 "chưa commit" trong khi bản hiện tại là 2.15.8.
- Hồ sơ nói đã bỏ khoá/mã nhưng dòng 100 vẫn có IP máy ảo, user SSH và đường dẫn khoá. Che trước khi gửi ra ngoài.

## 7. Trả lời 5 câu hỏi của hồ sơ
- **Qwen3-0.6B làm Bộ não chung?** Chưa đủ bằng chứng; thử encoder hoặc logit-scoring trước (cải tiến 1–2).
- **Kênh cập nhật có lỗ hổng?** Có: thiếu chữ ký số thật, nguy cơ injection qua gói (cải tiến 4).
- **Cách đánh giá:** như cải tiến 1.
- **Pháp lý:** giáo trình/Dược điển, Doraemon, quyền đọc thông báo, trọng số huấn luyện từ dữ liệu cá nhân.
- **Lộ trình:** hoàn tất bộ đo và định tuyến lai trên Qwen3-0.6B, rồi mới huấn luyện Gemma E2B.
