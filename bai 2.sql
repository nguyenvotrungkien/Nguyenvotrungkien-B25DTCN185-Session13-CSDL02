USE RikkeiClinicDB;
-- test lỗi chuyển lịch khám từ pending sang completed
update appointments
set status = 'completed'
where appointment_id = 104;
-- phải dùng old vì old là dữ liệu cũ đang tồn tại trong database trước khi update
-- nếu old.status = 'completed' nghĩa là lịch khám đã đóng sổ nên không được sửa nữa
-- xóa trigger cũ
drop trigger if exists preventstatusrevert;
delimiter $$
-- tạo lại trigger đúng logic
create trigger preventstatusrevert
before update
on appointments
for each row
begin
    -- nếu trạng thái cũ đã completed thì chặn mọi cập nhật
    if old.status = 'completed' then
        signal sqlstate '45000'
        set message_text = 'loi: khong duoc thay doi lich kham da completed';
    end if;
end $$
delimiter ;
-- test đúng pending sang completed được phép
update appointments
set status = 'completed'
where appointment_id = 104;
-- test lỗi completed sang cancelled bị chặn
update appointments
set status = 'cancelled'
where appointment_id = 105;