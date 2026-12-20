Project Progress Log – 14/12/2026
1. Mục tiêu

Trong lần rà soát này, project FastAPI User Management tiếp tục được kiểm tra và hoàn thiện, chủ yếu tập trung vào phần Python Analytics, các câu truy vấn SQL và cách đồng bộ dữ liệu lên dashboard.

Một số lỗi nhỏ liên quan đến xử lý dữ liệu, cách tính KPI và lựa chọn file diary cũng được kiểm tra lại. Đây không phải là những thay đổi lớn về kiến trúc, nhưng có thể ảnh hưởng đến kết quả phân tích hoặc khiến chương trình gặp lỗi trong một số trường hợp cụ thể.

2. Các phần chính của project hiện tại

Project hiện có các thành phần chính:

Backend: FastAPI.
Database: PostgreSQL, lưu thông tin người dùng và bài viết.
ORM và Migration: SQLAlchemy và Alembic.
Authentication: JWT cho chức năng đăng nhập và phân quyền.
SQL Analytics: Các file SQL phục vụ truy vấn, thống kê và tính KPI.
Python Analytics: Sử dụng Pandas để tổng hợp dữ liệu người dùng và bài viết.
Dashboard: Next.js hiển thị tiến độ học tập và một số số liệu phân tích.

Hiện tại, dashboard sử dụng dữ liệu snapshot được tổng hợp từ diary, SQL và JSON. Vì vậy, các số liệu hiển thị chưa tự động cập nhật theo database mà cần chạy lại bước đồng bộ khi dữ liệu nguồn thay đổi.

3. Những vấn đề đã rà soát và điều chỉnh
3.1. Python Analytics

1. Truy vấn dữ liệu User

Trước đây, hàm lấy dữ liệu người dùng truy vấn toàn bộ đối tượng User, trong khi phần phân tích chỉ sử dụng một số trường như id, name, email và role.

Phần này đã được điều chỉnh để chỉ lấy những cột cần thiết, tránh truy vấn thêm dữ liệu không được sử dụng, chẳng hạn như password hash.

2. DataFrame bài viết khi không có dữ liệu

Một trường hợp được phát hiện là khi database chưa có bài viết, pd.DataFrame(data) có thể tạo DataFrame không có cột.

Điều này khiến các hàm xử lý phía sau gặp lỗi khi truy cập user_id.

Để xử lý, DataFrame được khởi tạo với danh sách cột cố định. Nhờ vậy, cấu trúc dữ liệu vẫn được giữ nguyên ngay cả khi chưa có bản ghi nào.

3. Cách tính trung bình số bài viết trên mỗi người dùng

Phần tính trung bình trước đây chỉ tính những người đã có bài viết, nhưng tên kết quả lại thể hiện ý nghĩa trung bình trên mỗi người dùng.

Hai cách tính này có mẫu số khác nhau nên có thể dẫn đến kết quả không chính xác với mục đích thống kê.

Hàm đã được điều chỉnh theo hai trường hợp:

Khi có users_df: tính trung bình trên toàn bộ người dùng, bao gồm cả những người chưa đăng bài.
Khi không có users_df: chỉ tính trung bình trên nhóm người đã đăng bài, không tự giả định tổng số người dùng.

Ngoài ra, phần kiểm tra đầu vào và sắp xếp danh sách người dùng có nhiều bài viết cũng được bổ sung để kết quả ổn định hơn.

3.2. SQL Analytics

Một số lỗi trong các file SQL được phát hiện và điều chỉnh:

File Q003_largest_10_user_accounts.sql có một dòng tiêu đề tiếng Việt chưa được comment, có thể khiến PostgreSQL báo lỗi cú pháp.
Truy vấn trong Q003 sử dụng role analyst, trong khi project hiện chỉ có hai role là user và admin.
File Q001_list_cohort_users.sql sử dụng ADMIN viết hoa, không khớp với giá trị role đang lưu trong database.
File kiểm tra database sử dụng sai mẫu email cohort, khiến kết quả đếm có thể luôn bằng 0.
KPI 7 trước đây tính nhóm top 10% trên toàn bộ User, bao gồm cả những người chưa từng đăng bài. Phần này được điều chỉnh để chỉ xét những người thực sự có bài viết.
Phần thống kê tăng trưởng theo tháng được bổ sung các tháng không có phát sinh dữ liệu với giá trị 0, giúp việc so sánh giữa các tháng rõ ràng hơn.
Script tạo dữ liệu mẫu được bổ sung bước kiểm tra tài khoản có sẵn trước khi chạy, tránh trường hợp thiếu nguồn password hash nhưng script vẫn chạy mà không tạo được dữ liệu.

Các thay đổi trên hiện mới được rà soát ở mức code và logic truy vấn. Việc xác nhận kết quả thực tế vẫn cần thực hiện trên PostgreSQL.

3.3. Đồng bộ dữ liệu lên dashboard

Script đồng bộ trước đây chỉ nhận diện file diary có tên theo khoảng ngày, ví dụ:

YYYY-MM-DD-to-YYYY-MM-DD-current-progress.md

Tuy nhiên, trong project cũng có những file sử dụng định dạng một ngày:

YYYY-MM-DD-current-progress.md

Điều này có thể khiến script bỏ qua diary mới hơn và sử dụng nhầm dữ liệu từ file cũ.

Phần tìm kiếm diary đã được điều chỉnh để nhận diện cả hai định dạng tên file và lựa chọn file có ngày kết thúc mới nhất.

4. Kiểm tra sau khi điều chỉnh

Các kiểm tra đã thực hiện trong lần rà soát này:

Hạng mục	Kết quả
Python syntax (py_compile)	Đạt
Analytics helpers	10 tests passed
JavaScript syntax (node --check)	Đạt
Script đồng bộ dashboard	Chạy thử thành công trên dữ liệu mẫu
SQL queries	Chưa chạy trực tiếp trên PostgreSQL

Đối với phần SQL, hiện chưa có kết quả kiểm tra trực tiếp trên PostgreSQL vì cần kết nối database của project.

Do đó, các câu truy vấn sau khi chỉnh sửa vẫn cần được chạy lại trong môi trường thực tế để xác nhận kết quả.

5. Những điều rút ra sau lần rà soát

Qua quá trình kiểm tra và sửa lỗi, có một số điểm đáng chú ý:

Khi làm việc với Pandas, cần chú ý đến trường hợp DataFrame không có dữ liệu, thay vì chỉ kiểm tra khi dữ liệu đã tồn tại.
Khi tính trung bình hoặc tỷ lệ, cần xác định rõ đối tượng được tính và mẫu số sử dụng.
Các giá trị trong SQL cần khớp với dữ liệu thực tế trong database. Những khác biệt nhỏ như tên role hoặc chữ hoa, chữ thường cũng có thể khiến truy vấn không trả về kết quả mong muốn.
Dashboard sử dụng snapshot cần có bước đồng bộ lại khi dữ liệu nguồn thay đổi.
Sau khi sửa code, nên có test cho chính trường hợp từng gây lỗi để kiểm tra lại, thay vì chỉ dựa vào việc đọc code.

Đây đều là những vấn đề không quá phức tạp, nhưng trong quá trình phát triển project cần được chú ý để tránh ảnh hưởng đến dữ liệu và kết quả cuối cùng.

6. Công việc tiếp theo

Các bước cần thực hiện tiếp theo:

Áp dụng file patch vào source code tại thư mục gốc của project.
Kiểm tra lại các thay đổi bằng git diff trước khi commit.
Chạy toàn bộ test backend trong môi trường đã cài đặt đầy đủ dependencies.
Chạy các file SQL đã chỉnh sửa trên PostgreSQL và đối chiếu kết quả.
Chạy lại KPI 7, sau đó cập nhật analytics-kpi.snapshot.json dựa trên số liệu đã được kiểm tra.
Chạy npm run sync-progress, npm run lint và npm run build trong thư mục mentor-web.

Lưu ý: KPI snapshot hiện tại chưa được thay đổi vì các truy vấn SQL cần được chạy và xác nhận trên PostgreSQL trước khi cập nhật số liệu mới.

Project progress log – 14 December 2026