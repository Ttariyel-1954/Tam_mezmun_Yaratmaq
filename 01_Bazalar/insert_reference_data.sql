-- =====================================================
-- Reference Məlumatları Yükləmək
-- =====================================================

\c arti_education_full

-- =====================================================
-- 1. ÖLKƏLƏR (8 ölkə)
-- =====================================================

INSERT INTO countries (code, name_az, name_en, education_rank, specialty) VALUES
('AZ', 'Azərbaycan', 'Azerbaijan', 0, 'Milli standartlar'),
('FI', 'Finlandiya', 'Finland', 1, 'Ümumi keyfiyyət'),
('SG', 'Sinqapur', 'Singapore', 2, 'STEM excellence'),
('EE', 'Estoniya', 'Estonia', 3, 'Rəqəmsal təhsil'),
('JP', 'Yaponiya', 'Japan', 6, 'Disiplin və keyfiyyət'),
('CA', 'Kanada', 'Canada', 4, 'İnklyuziv təhsil'),
('KR', 'Cənubi Koreya', 'South Korea', 5, 'STEM və innovasiya'),
('GB', 'Böyük Britaniya', 'United Kingdom', 7, 'Cambridge sistem')
ON CONFLICT (code) DO NOTHING;

-- =====================================================
-- 2. SİNİFLƏR (1-11)
-- =====================================================

INSERT INTO grades (grade_number, level_az, level_en, age_range, stage) VALUES
(1, 'I sinif', 'Grade 1', '6-7', 'İbtidai'),
(2, 'II sinif', 'Grade 2', '7-8', 'İbtidai'),
(3, 'III sinif', 'Grade 3', '8-9', 'İbtidai'),
(4, 'IV sinif', 'Grade 4', '9-10', 'İbtidai'),
(5, 'V sinif', 'Grade 5', '10-11', 'Ümumi orta'),
(6, 'VI sinif', 'Grade 6', '11-12', 'Ümumi orta'),
(7, 'VII sinif', 'Grade 7', '12-13', 'Ümumi orta'),
(8, 'VIII sinif', 'Grade 8', '13-14', 'Ümumi orta'),
(9, 'IX sinif', 'Grade 9', '14-15', 'Ümumi orta'),
(10, 'X sinif', 'Grade 10', '15-16', 'Tam orta'),
(11, 'XI sinif', 'Grade 11', '16-17', 'Tam orta')
ON CONFLICT (grade_number) DO NOTHING;

-- =====================================================
-- 3. FƏNLƏR (17 fənn)
-- =====================================================

INSERT INTO subjects (code, name_az, name_en, category, hours_per_week_min, hours_per_week_max) VALUES
('MATH', 'Riyaziyyat', 'Mathematics', 'STEM', 3, 6),
('PHYS', 'Fizika', 'Physics', 'STEM', 2, 4),
('CHEM', 'Kimya', 'Chemistry', 'STEM', 2, 4),
('BIOL', 'Biologiya', 'Biology', 'STEM', 2, 4),
('INFO', 'İnformatika', 'Computer Science', 'STEM', 1, 3),
('AZLG', 'Azərbaycan dili', 'Azerbaijani Language', 'Language', 4, 6),
('AZLT', 'Azərbaycan ədəbiyyatı', 'Azerbaijani Literature', 'Language', 2, 4),
('ENGL', 'İngilis dili', 'English Language', 'Language', 2, 4),
('RUSL', 'Rus dili', 'Russian Language', 'Language', 2, 3),
('HIST', 'Tarix', 'History', 'Humanities', 2, 3),
('GEOG', 'Coğrafiya', 'Geography', 'Humanities', 2, 3),
('LAWS', 'Hüquq', 'Law', 'Humanities', 1, 2),
('ECON', 'İqtisadiyyat', 'Economics', 'Humanities', 1, 2),
('ARTS', 'Rəsm', 'Art', 'Arts', 1, 2),
('MUSC', 'Musiqi', 'Music', 'Arts', 1, 2),
('SPTS', 'Bədən tərbiyəsi', 'Physical Education', 'Sports', 2, 3),
('TECH', 'Texnologiya', 'Technology', 'Practical', 1, 2)
ON CONFLICT (code) DO NOTHING;

-- =====================================================
-- Yoxlama
-- =====================================================

SELECT 'Ölkələr:' as info, COUNT(*) as say FROM countries
UNION ALL
SELECT 'Siniflər:' as info, COUNT(*) as say FROM grades
UNION ALL
SELECT 'Fənlər:' as info, COUNT(*) as say FROM subjects;

COMMIT;
