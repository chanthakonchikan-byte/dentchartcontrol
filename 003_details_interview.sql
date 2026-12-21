-- รันหลัง schema.sql และ 002_queue.sql ใน Supabase > SQL Editor (รันซ้ำได้ ไม่ทำลายข้อมูลเดิม)
-- details   : รายละเอียดรายซี่ เช่น {"16":{"s":["M","O"],"fl":2,"tx":["xray"],"note":"สงสัยผุด้านประชิด"}}
--             s = ตำแหน่ง (M D B L O), fl = ระดับฟันตกกระ Dean 0-5, tx = ตรวจเพิ่มเติม/แผนรายซี่
-- interview : {"form":"c6","version":1,"title":"...","answers":{"q1":"..."}}
alter table exams
  add column if not exists details jsonb,
  add column if not exists interview jsonb;
-- นโยบาย RLS เดิมของตาราง exams ครอบคลุมคอลัมน์ใหม่แล้ว ไม่ต้องเพิ่ม
