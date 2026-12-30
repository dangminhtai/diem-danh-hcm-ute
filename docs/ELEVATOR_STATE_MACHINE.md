# Thang máy A1

```mermaid
stateDiagram-v2
    [*] --> Board
    Board --> Close: lượt đầu từ 1
    Board --> Select: lên lại từ 4
    Select --> Close: chọn 1
    Close --> Travel
    Travel --> Open: đến chiếu nghỉ 4
    Open --> Leave: biển về 04
    Leave --> Board: tự gọi lại
    Leave --> Bench: đã trở về ít nhất một lần
```

Tầng thực lưu lần cập bến. Bảng lượt đầu 01, 02, 03, 04. Lượt sau dừng ở 1,83 giây đến khi bấm 1, phím số, E, Enter hoặc chuột trái. Nút khác không điều khiển cabin. Trong hành trình trở về, biển 04, 03, 02, 01, cửa mở lại tầng 4. Mốc 3,45 đến trước 4,38 giây là 02. Mốc 5,54 mở cửa, từ 6,17 biển mới trả về 04. Thời gian chỉ tiến khi đang đi. Esc giữ nguyên trạng thái và âm thanh. Rời chuyến mới ghi đĩa.

Số chuyến đã xong dùng trường loops cũ. Số lần quay lại là max(0, loops − 1). Trước đây phép chia 0,73 giây đẩy biển qua 01 từ giây 4,01 trước lúc kiểm tra ở 4,12. Nay bộ điều khiển quyết định cả nhịp và biển theo từng pha. Chuyến 3 mới báo quá tải kèm giọng nữ, 4 tiếng xì xào, 5 bóng, 6 ngón tay. Các chuyến sau luân phiên ba tín hiệu không lời. Mốc 12 bắt đầu ở chuyến đã xong thứ nhất, các mốc muộn hơn đã hoàn tất vòng.
