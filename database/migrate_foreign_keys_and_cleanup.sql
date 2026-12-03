USE vku_judge;

-- =========================================================================
-- CHUẨN HÓA CƠ SỞ DỮ LIỆU: KHÓA NGOẠI (FOREIGN KEYS) & DỌN CỘT THỪA
-- Bảo đảm toàn vẹn dữ liệu tham chiếu cho cả 13 bảng (InnoDB)
-- =========================================================================

-- 1. Dọn dẹp các bản ghi mồ côi (nếu có) trước khi gắn khóa ngoại
UPDATE submissions SET classroom_id = NULL WHERE classroom_id IS NOT NULL AND classroom_id NOT IN (SELECT id FROM classrooms);
UPDATE submissions SET contest_id = NULL WHERE contest_id IS NOT NULL AND contest_id NOT IN (SELECT id FROM contests);
UPDATE submission_results SET test_case_id = NULL WHERE test_case_id IS NOT NULL AND test_case_id NOT IN (SELECT id FROM test_cases);
DELETE FROM submission_results WHERE submission_id NOT IN (SELECT id FROM submissions);
DELETE FROM classroom_members WHERE classroom_id NOT IN (SELECT id FROM classrooms) OR user_id NOT IN (SELECT id FROM users);
DELETE FROM classroom_assignments WHERE classroom_id NOT IN (SELECT id FROM classrooms) OR problem_id NOT IN (SELECT id FROM problems);
UPDATE contests SET created_by = NULL WHERE created_by IS NOT NULL AND created_by NOT IN (SELECT id FROM users);
DELETE FROM contest_problems WHERE contest_id NOT IN (SELECT id FROM contests) OR problem_id NOT IN (SELECT id FROM problems);
DELETE FROM contest_registrations WHERE contest_id NOT IN (SELECT id FROM contests) OR user_id NOT IN (SELECT id FROM users);
DELETE FROM problem_comments WHERE problem_id NOT IN (SELECT id FROM problems) OR user_id NOT IN (SELECT id FROM users);
DELETE FROM problem_comment_likes WHERE comment_id NOT IN (SELECT id FROM problem_comments) OR user_id NOT IN (SELECT id FROM users);

-- 2. Xóa 3 cột thừa từ phiên bản Hibernate cũ (luôn NULL, không còn sử dụng)
SET @s1 = (SELECT IF(COUNT(*) > 0, 'ALTER TABLE problems DROP COLUMN time_limit', 'SELECT 1')
           FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'vku_judge' AND TABLE_NAME = 'problems' AND COLUMN_NAME = 'time_limit');
PREPARE stmt1 FROM @s1; EXECUTE stmt1; DEALLOCATE PREPARE stmt1;

SET @s2 = (SELECT IF(COUNT(*) > 0, 'ALTER TABLE problems DROP COLUMN memory_limit', 'SELECT 1')
           FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'vku_judge' AND TABLE_NAME = 'problems' AND COLUMN_NAME = 'memory_limit');
PREPARE stmt2 FROM @s2; EXECUTE stmt2; DEALLOCATE PREPARE stmt2;

SET @s3 = (SELECT IF(COUNT(*) > 0, 'ALTER TABLE submissions DROP COLUMN execution_time', 'SELECT 1')
           FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'vku_judge' AND TABLE_NAME = 'submissions' AND COLUMN_NAME = 'execution_time');
PREPARE stmt3 FROM @s3; EXECUTE stmt3; DEALLOCATE PREPARE stmt3;

-- 3. Bổ sung đầy đủ Khóa ngoại (Foreign Keys) cho 9 bảng còn lại + cột mở rộng của submissions

-- 3.1. submissions -> classrooms & contests (ON DELETE SET NULL)
ALTER TABLE submissions
  ADD CONSTRAINT fk_sub_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT fk_sub_contest   FOREIGN KEY (contest_id)   REFERENCES contests(id)   ON DELETE SET NULL ON UPDATE CASCADE;

-- 3.2. submission_results -> submissions (CASCADE) & test_cases (SET NULL)
ALTER TABLE submission_results
  ADD CONSTRAINT fk_sr_submission FOREIGN KEY (submission_id) REFERENCES submissions(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_sr_testcase   FOREIGN KEY (test_case_id)  REFERENCES test_cases(id)  ON DELETE SET NULL ON UPDATE CASCADE;

-- 3.3. classrooms -> users (teacher)
ALTER TABLE classrooms
  ADD CONSTRAINT fk_cls_teacher FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.4. classroom_members -> classrooms & users (CASCADE)
ALTER TABLE classroom_members
  ADD CONSTRAINT fk_cm_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_cm_user      FOREIGN KEY (user_id)      REFERENCES users(id)      ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.5. classroom_assignments -> classrooms & problems (CASCADE)
ALTER TABLE classroom_assignments
  ADD CONSTRAINT fk_ca_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_ca_problem   FOREIGN KEY (problem_id)   REFERENCES problems(id)   ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.6. contests -> users (creator, SET NULL)
ALTER TABLE contests
  ADD CONSTRAINT fk_cnt_creator FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE;

-- 3.7. contest_problems -> contests & problems (CASCADE)
ALTER TABLE contest_problems
  ADD CONSTRAINT fk_cp_contest FOREIGN KEY (contest_id) REFERENCES contests(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_cp_problem FOREIGN KEY (problem_id) REFERENCES problems(id) ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.8. contest_registrations -> contests & users (CASCADE)
ALTER TABLE contest_registrations
  ADD CONSTRAINT fk_cr_contest FOREIGN KEY (contest_id) REFERENCES contests(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_cr_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.9. problem_comments -> problems & users (CASCADE)
ALTER TABLE problem_comments
  ADD CONSTRAINT fk_pc_problem FOREIGN KEY (problem_id) REFERENCES problems(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_pc_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE ON UPDATE CASCADE;

-- 3.10. problem_comment_likes -> problem_comments & users (CASCADE)
ALTER TABLE problem_comment_likes
  ADD CONSTRAINT fk_pcl_comment FOREIGN KEY (comment_id) REFERENCES problem_comments(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_pcl_user    FOREIGN KEY (user_id)    REFERENCES users(id)            ON DELETE CASCADE ON UPDATE CASCADE;
