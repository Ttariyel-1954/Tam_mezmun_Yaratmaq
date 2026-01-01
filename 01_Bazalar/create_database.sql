-- =====================================================
-- TAM LAYİHƏ - ARTI Education Database
-- Müəllif: ARTI - Assessment, Analysis and Monitoring
-- Tarix: 2025-01-01
-- =====================================================

-- Database yaratmaq (əgər yoxdursa)
DROP DATABASE IF EXISTS arti_education_full;
CREATE DATABASE arti_education_full
    WITH 
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TEMPLATE = template0;

-- Database-ə qoşulmaq
\c arti_education_full

-- =====================================================
-- 1. ƏSAS REFERENCE CƏDVƏLLƏRİ
-- =====================================================

-- Ölkələr cədvəli
CREATE TABLE IF NOT EXISTS countries (
    id SERIAL PRIMARY KEY,
    code VARCHAR(2) UNIQUE NOT NULL,
    name_az VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    education_rank INTEGER DEFAULT 0,
    specialty TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Fənlər cədvəli
CREATE TABLE IF NOT EXISTS subjects (
    id SERIAL PRIMARY KEY,
    code VARCHAR(20) UNIQUE NOT NULL,
    name_az VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    hours_per_week_min INTEGER,
    hours_per_week_max INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Siniflər cədvəli
CREATE TABLE IF NOT EXISTS grades (
    id SERIAL PRIMARY KEY,
    grade_number INTEGER UNIQUE NOT NULL,
    level_az VARCHAR(50) NOT NULL,
    level_en VARCHAR(50) NOT NULL,
    age_range VARCHAR(10),
    stage VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 2. STANDARTLAR CƏDVƏLİ
-- =====================================================

CREATE TABLE IF NOT EXISTS standards (
    id SERIAL PRIMARY KEY,
    country_id INTEGER REFERENCES countries(id),
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    
    -- Məzmun
    standard_text TEXT NOT NULL,
    learning_objectives TEXT,
    competencies TEXT,
    assessment_criteria TEXT,
    
    -- Meta məlumat
    document_source TEXT,
    upload_date DATE DEFAULT CURRENT_DATE,
    file_path TEXT,
    
    -- AI qeydləri
    is_ai_generated BOOLEAN DEFAULT FALSE,
    generation_model VARCHAR(50),
    generation_prompt TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(country_id, subject_id, grade_id)
);

-- =====================================================
-- 3. KURRİKULUMLAR CƏDVƏLİ
-- =====================================================

CREATE TABLE IF NOT EXISTS curricula (
    id SERIAL PRIMARY KEY,
    country_id INTEGER REFERENCES countries(id),
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    standard_id INTEGER REFERENCES standards(id),
    
    -- Məzmun
    curriculum_text TEXT NOT NULL,
    topics TEXT,
    learning_activities TEXT,
    resources TEXT,
    weekly_hours INTEGER,
    
    -- Meta məlumat
    document_source TEXT,
    upload_date DATE DEFAULT CURRENT_DATE,
    file_path TEXT,
    
    -- AI qeydləri
    is_ai_generated BOOLEAN DEFAULT FALSE,
    generation_model VARCHAR(50),
    generation_prompt TEXT,
    base_standard_id INTEGER,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(country_id, subject_id, grade_id)
);

-- =====================================================
-- 4. DƏRSLİKLƏR CƏDVƏLİ
-- =====================================================

CREATE TABLE IF NOT EXISTS textbooks (
    id SERIAL PRIMARY KEY,
    country_id INTEGER REFERENCES countries(id),
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    curriculum_id INTEGER REFERENCES curricula(id),
    
    -- Məzmun
    textbook_content TEXT NOT NULL,
    chapters TEXT,
    exercises TEXT,
    examples TEXT,
    
    -- Meta məlumat
    title VARCHAR(200),
    authors TEXT,
    publisher VARCHAR(200),
    year INTEGER,
    isbn VARCHAR(20),
    document_source TEXT,
    upload_date DATE DEFAULT CURRENT_DATE,
    file_path TEXT,
    
    -- AI qeydləri
    is_ai_generated BOOLEAN DEFAULT FALSE,
    generation_model VARCHAR(50),
    generation_prompt TEXT,
    base_curriculum_id INTEGER,
    base_standard_id INTEGER,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(country_id, subject_id, grade_id)
);

-- =====================================================
-- 5. QARŞILAŞDIRMA VƏ ANALİZ CƏDVƏLLƏRİ
-- =====================================================

-- Standartların müqayisəsi
CREATE TABLE IF NOT EXISTS standard_comparisons (
    id SERIAL PRIMARY KEY,
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    country1_id INTEGER REFERENCES countries(id),
    country2_id INTEGER REFERENCES countries(id),
    
    comparison_text TEXT,
    similarities TEXT,
    differences TEXT,
    recommendations TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Nümunəvi standartlar (final)
CREATE TABLE IF NOT EXISTS exemplary_standards (
    id SERIAL PRIMARY KEY,
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    
    standard_text TEXT NOT NULL,
    based_on_countries TEXT, -- JSON formatında ölkələr siyahısı
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_path TEXT
);

-- Nümunəvi kurrikulumlar (final)
CREATE TABLE IF NOT EXISTS exemplary_curricula (
    id SERIAL PRIMARY KEY,
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    exemplary_standard_id INTEGER REFERENCES exemplary_standards(id),
    
    curriculum_text TEXT NOT NULL,
    based_on_countries TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_path TEXT
);

-- Nümunəvi dərsliklər (final)
CREATE TABLE IF NOT EXISTS exemplary_textbooks (
    id SERIAL PRIMARY KEY,
    subject_id INTEGER REFERENCES subjects(id),
    grade_id INTEGER REFERENCES grades(id),
    exemplary_curriculum_id INTEGER REFERENCES exemplary_curricula(id),
    exemplary_standard_id INTEGER REFERENCES exemplary_standards(id),
    
    textbook_content TEXT NOT NULL,
    based_on_countries TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_path TEXT
);

-- =====================================================
-- 6. İNDEKSLƏR (Performans üçün)
-- =====================================================

CREATE INDEX idx_standards_country ON standards(country_id);
CREATE INDEX idx_standards_subject ON standards(subject_id);
CREATE INDEX idx_standards_grade ON standards(grade_id);

CREATE INDEX idx_curricula_country ON curricula(country_id);
CREATE INDEX idx_curricula_subject ON curricula(subject_id);
CREATE INDEX idx_curricula_grade ON curricula(grade_id);

CREATE INDEX idx_textbooks_country ON textbooks(country_id);
CREATE INDEX idx_textbooks_subject ON textbooks(subject_id);
CREATE INDEX idx_textbooks_grade ON textbooks(grade_id);

-- =====================================================
-- 7. UPDATED_AT TRİGGERLƏRİ
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_countries_updated_at BEFORE UPDATE ON countries
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subjects_updated_at BEFORE UPDATE ON subjects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_grades_updated_at BEFORE UPDATE ON grades
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_standards_updated_at BEFORE UPDATE ON standards
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_curricula_updated_at BEFORE UPDATE ON curricula
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_textbooks_updated_at BEFORE UPDATE ON textbooks
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
COMMIT;
-- =====================================================
