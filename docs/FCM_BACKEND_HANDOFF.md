# Yêu cầu backend cho FCM JobVN

File `service-account.json.json` đi kèm là Firebase Admin service account của
project `jobvn-viec-nhanh-quanh-day`. Chỉ lưu file trong secret manager hoặc
ngoài source code backend, cấu hình qua `GOOGLE_APPLICATION_CREDENTIALS`; tuyệt
đối không commit Git, không trả file hoặc private key về Flutter/API.

Backend cần dùng Firebase Admin SDK và bổ sung hai API có Bearer authentication:

```http
POST /api/v1/devices/fcm-tokens
Content-Type: application/json

{
  "token": "<FCM registration token>",
  "platform": "android"
}
```

API trên phải upsert `token` theo tài khoản hiện tại. Một tài khoản có
thể có nhiều thiết bị; một token chỉ được gắn với một tài khoản tại một
thời điểm.

```http
DELETE /api/v1/devices/fcm-tokens

{
  "token": "<FCM registration token>"
}
```

Khi nghiệp vụ phát sinh thông báo, backend phải tạo bản ghi notification trong
database trước, sau đó gửi FCM đến các installation đang hoạt động của tài khoản:

```ts
await getMessaging().send({
  token: fcmToken,
  notification: {
    title: notification.title,
    body: notification.message,
  },
  data: {
    notificationId: notification.id,
    type: notification.type,
  },
  android: {
    priority: 'high',
    notification: { channelId: 'jobvn_notifications' },
  },
});
```

Mọi giá trị trong `data` phải là chuỗi. `notificationId` là bắt buộc vì Flutter
sẽ gọi `GET /api/v1/notifications/{id}/target` để kiểm tra quyền và điều hướng.
Không đưa access token, email hoặc dữ liệu nhạy cảm vào FCM payload. Khi Firebase
trả lỗi token không còn đăng ký, backend cần đánh dấu/xóa token
đó. Đồng thời cập nhật OpenAPI sau khi thêm hai endpoint trên.
