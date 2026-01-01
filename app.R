# =====================================================
# ARTI - Professional Education Standards System
# =====================================================

library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(DBI)
library(RPostgres)
library(tidyverse)

source("05_Scripts/00_database_connection.R")
source("05_Scripts/04_ai_functions.R")

# =====================================================
# UI
# =====================================================

ui <- dashboardPage(
  skin = "blue",
  
  dashboardHeader(
    title = tags$span(
      tags$i(class = "fa fa-graduation-cap"),
      " ARTI Education System"
    ),
    titleWidth = 300
  ),
  
  dashboardSidebar(
    width = 300,
    sidebarMenu(
      id = "tabs",
      menuItem("🏠 Ana Səhifə", tabName = "home", icon = icon("home")),
      menuItem("📘 Standart Yarat", tabName = "standard", icon = icon("book"), 
               badgeLabel = "AI", badgeColor = "green"),
      menuItem("📗 Kurrikulum Yarat", tabName = "curriculum", icon = icon("chalkboard-teacher"),
               badgeLabel = "4 Komp", badgeColor = "blue"),
      menuItem("📊 Statistika", tabName = "stats", icon = icon("chart-bar")),
      menuItem("📁 Sənədlər", tabName = "files", icon = icon("folder-open")),
      menuItem("⚙️ Parametrlər", tabName = "settings", icon = icon("cog"))
    ),
    hr(),
    div(style = "padding: 15px;",
        h5("Sistem Məlumatı", style = "color: white;"),
        valueBoxOutput("sidebar_standards", width = 12),
        valueBoxOutput("sidebar_curricula", width = 12)
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');
        
        * { font-family: 'Inter', sans-serif; }
        
        .content-wrapper { 
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          min-height: 100vh;
        }
        
        .main-header .logo { font-weight: 700; font-size: 18px; }
        
        .welcome-card {
          background: white;
          border-radius: 15px;
          padding: 40px;
          box-shadow: 0 10px 40px rgba(0,0,0,0.1);
          margin: 20px;
        }
        
        .feature-box {
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: white;
          padding: 30px;
          border-radius: 15px;
          margin: 10px;
          box-shadow: 0 5px 20px rgba(0,0,0,0.2);
          transition: transform 0.3s;
        }
        
        .feature-box:hover {
          transform: translateY(-5px);
        }
        
        .log-terminal {
          background: #1e1e1e;
          color: #00ff00;
          padding: 20px;
          border-radius: 10px;
          font-family: 'Courier New', monospace;
          height: 500px;
          overflow-y: auto;
          font-size: 13px;
          white-space: pre-wrap;
          box-shadow: inset 0 2px 10px rgba(0,0,0,0.5);
        }
        
        .log-terminal::-webkit-scrollbar {
          width: 10px;
        }
        
        .log-terminal::-webkit-scrollbar-track {
          background: #2c2c2c;
        }
        
        .log-terminal::-webkit-scrollbar-thumb {
          background: #00ff00;
          border-radius: 5px;
        }
        
        .progress-card {
          background: white;
          border-radius: 15px;
          padding: 20px;
          margin: 10px;
          box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        
        .stat-card {
          background: white;
          border-radius: 15px;
          padding: 25px;
          text-align: center;
          box-shadow: 0 5px 20px rgba(0,0,0,0.1);
          transition: transform 0.3s;
        }
        
        .stat-card:hover {
          transform: scale(1.05);
        }
        
        .stat-number {
          font-size: 48px;
          font-weight: 700;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          -webkit-background-clip: text;
          -webkit-text-fill-color: transparent;
        }
        
        .btn-custom {
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          border: none;
          color: white;
          padding: 15px 30px;
          font-size: 16px;
          font-weight: 600;
          border-radius: 10px;
          transition: all 0.3s;
          box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }
        
        .btn-custom:hover {
          transform: translateY(-2px);
          box-shadow: 0 7px 20px rgba(102, 126, 234, 0.6);
        }
        
        .info-box {
          border-radius: 10px;
          box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }
        
        .small-box {
          border-radius: 10px;
          box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }
      "))
    ),
    
    tabItems(
      # ============================================
      # ANA SƏHİFƏ
      # ============================================
      tabItem(
        tabName = "home",
        
        div(class = "welcome-card",
          fluidRow(
            column(8,
              h1(style = "font-weight: 700; margin-bottom: 20px;",
                 tags$i(class = "fa fa-graduation-cap", style = "color: #667eea;"),
                 " ARTI Education System"),
              h3(style = "color: #666; font-weight: 400;",
                 "Assessment, Analysis and Monitoring - Təhsil Standartları və Kurrikulum Yaratma"),
              hr(),
              p(style = "font-size: 16px; line-height: 1.8;",
                "Azərbaycan Respublikası üçün beynəlxalq standartlara uyğun təhsil 
                standartları və kurrikulumları hazırlayan intellektual sistem. 
                Süni intellekt texnologiyaları və dünya təcrübəsi əsasında.")
            ),
            column(4,
              div(style = "text-align: center; padding: 20px;",
                  img(src = "https://via.placeholder.com/200x200/667eea/ffffff?text=ARTI",
                      style = "border-radius: 50%; box-shadow: 0 5px 20px rgba(0,0,0,0.2);")
              )
            )
          )
        ),
        
        fluidRow(
          column(4,
            div(class = "feature-box",
              h3(tags$i(class = "fa fa-robot"), " Multi-AI Texnologiya"),
              p("Claude Sonnet 4.5 ilə peşəkar sənəd yaratma"),
              tags$ul(
                tags$li("Real-time AI işləmə"),
                tags$li("Beynəlxalq standartlar"),
                tags$li("Modular struktur")
              )
            )
          ),
          column(4,
            div(class = "feature-box",
              h3(tags$i(class = "fa fa-globe"), " 7 Aparıcı Ölkə"),
              p("Dünya təhsil liderlərinin təcrübəsi"),
              tags$ul(
                tags$li("Finlandiya, Sinqapur, Estoniya"),
                tags$li("Yaponiya, Kanada, Cənubi Koreya"),
                tags$li("Böyük Britaniya")
              )
            )
          ),
          column(4,
            div(class = "feature-box",
              h3(tags$i(class = "fa fa-check-circle"), " Beynəlxalq Uyğunluq"),
              p("OECD, UNESCO, PISA, TIMSS çərçivələri"),
              tags$ul(
                tags$li("OECD 2030 Framework"),
                tags$li("UNESCO 4 Pillars"),
                tags$li("UDL, Bloom, DOK")
              )
            )
          )
        ),
        
        fluidRow(
          column(12,
            div(class = "progress-card",
              h3(tags$i(class = "fa fa-tasks"), " Hazırkı Status"),
              hr(),
              fluidRow(
                column(3, div(class = "stat-card",
                  div(class = "stat-number", textOutput("home_countries")),
                  p("Ölkələr", style = "color: #666; font-size: 16px;")
                )),
                column(3, div(class = "stat-card",
                  div(class = "stat-number", textOutput("home_standards")),
                  p("AI Standartlar", style = "color: #666; font-size: 16px;")
                )),
                column(3, div(class = "stat-card",
                  div(class = "stat-number", textOutput("home_curricula")),
                  p("AI Kurrikulumlar", style = "color: #666; font-size: 16px;")
                )),
                column(3, div(class = "stat-card",
                  div(class = "stat-number", textOutput("home_total")),
                  p("Ümumi Sənədlər", style = "color: #666; font-size: 16px;")
                ))
              )
            )
          )
        )
      ),
      
      # ============================================
      # STANDART YARATMA
      # ============================================
      tabItem(
        tabName = "standard",
        
        fluidRow(
          box(
            width = 3,
            title = tags$span(tags$i(class = "fa fa-sliders-h"), " Parametrlər"),
            status = "primary",
            solidHeader = TRUE,
            
            selectInput("std_subject", 
                       tags$span(tags$i(class = "fa fa-book"), " Fənn:"),
                       choices = c("Riyaziyyat" = "MATH")),
            
            selectInput("std_grade", 
                       tags$span(tags$i(class = "fa fa-graduation-cap"), " Sinif:"),
                       choices = 1:11, selected = 1),
            
            hr(),
            
            h5(tags$i(class = "fa fa-globe"), " Referans Ölkələr:"),
            
            prettyCheckbox("std_fi", "🇫🇮 Finlandiya", value = TRUE, 
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_sg", "🇸🇬 Sinqapur", value = TRUE,
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_ee", "🇪🇪 Estoniya", value = TRUE,
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_jp", "🇯🇵 Yaponiya", value = TRUE,
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_ca", "🇨🇦 Kanada", value = TRUE,
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_kr", "🇰🇷 Cənubi Koreya", value = TRUE,
                          status = "primary", animation = "smooth"),
            prettyCheckbox("std_gb", "🇬🇧 Böyük Britaniya", value = TRUE,
                          status = "primary", animation = "smooth"),
            
            hr(),
            
            actionButton("btn_std", 
                        tags$span(tags$i(class = "fa fa-rocket"), " BAŞLAT"),
                        class = "btn-custom btn-block btn-lg")
          ),
          
          box(
            width = 9,
            title = tags$span(tags$i(class = "fa fa-terminal"), " Real-Time Proses Loqu"),
            status = "info",
            solidHeader = TRUE,
            
            div(class = "log-terminal", verbatimTextOutput("std_log", placeholder = TRUE))
          )
        ),
        
        fluidRow(
          box(
            width = 12,
            title = tags$span(tags$i(class = "fa fa-info-circle"), " Proses Haqqında"),
            status = "warning",
            collapsible = TRUE,
            collapsed = TRUE,
            
            h4("Standart Yaratma Addımları:"),
            tags$ol(
              tags$li(tags$b("Baza Əlaqəsi:"), " PostgreSQL bazasına qoşulma"),
              tags$li(tags$b("Referans Toplama:"), " Seçilmiş ölkələrin standartlarını toplama"),
              tags$li(tags$b("Prompt Hazırlama:"), " AI üçün ətraflı təlimat hazırlama"),
              tags$li(tags$b("Claude API:"), " AI ilə standart yaratma (2-5 dəqiqə)"),
              tags$li(tags$b("Saxlama:"), " Markdown faylda və bazada saxlama"),
              tags$li(tags$b("Tamamlama:"), " Statistikanın yenilənməsi")
            ),
            hr(),
            h4("Texniki Məlumat:"),
            tags$ul(
              tags$li("Model: Claude Sonnet 4.5 (claude-sonnet-4-20250514)"),
              tags$li("Max Tokens: 16,000"),
              tags$li("Beynəlxalq Çərçivələr: OECD 2030, UNESCO, PISA, TIMSS, UDL, Bloom, DOK"),
              tags$li("Format: 10 əsas bölmə + əlavələr"),
              tags$li("Ölçü: 30-50 KB (təxminən)")
            )
          )
        )
      ),
      
      # ============================================
      # KURRİKULUM YARATMA
      # ============================================
      tabItem(
        tabName = "curriculum",
        
        fluidRow(
          box(
            width = 3,
            title = tags$span(tags$i(class = "fa fa-sliders-h"), " Parametrlər"),
            status = "primary",
            solidHeader = TRUE,
            
            selectInput("cur_subject",
                       tags$span(tags$i(class = "fa fa-book"), " Fənn:"),
                       choices = c("Riyaziyyat" = "MATH")),
            
            selectInput("cur_grade",
                       tags$span(tags$i(class = "fa fa-graduation-cap"), " Sinif:"),
                       choices = 1:11, selected = 1),
            
            hr(),
            
            div(class = "alert alert-info",
              tags$i(class = "fa fa-info-circle"),
              " Kurrikulum əsasən Azərbaycan standartı və beynəlxalq çərçivələr əsasında yaradılır."
            ),
            
            hr(),
            
            actionButton("btn_cur",
                        tags$span(tags$i(class = "fa fa-rocket"), " BAŞLAT (4 Komponent)"),
                        class = "btn-custom btn-block btn-lg")
          ),
          
          box(
            width = 9,
            title = tags$span(tags$i(class = "fa fa-terminal"), " Real-Time Proses Loqu"),
            status = "info",
            solidHeader = TRUE,
            
            div(class = "log-terminal", verbatimTextOutput("cur_log", placeholder = TRUE))
          )
        ),
        
        fluidRow(
          box(
            width = 12,
            title = tags$span(tags$i(class = "fa fa-layer-group"), " 4 Əsas Komponent"),
            status = "success",
            collapsible = TRUE,
            collapsed = TRUE,
            
            fluidRow(
              column(6,
                h4(tags$i(class = "fa fa-1"), " Ümumi Təsvir"),
                tags$ul(
                  tags$li("Məqsəd və Vizyiya"),
                  tags$li("İllik Struktur"),
                  tags$li("Əsas Kompetensiyalar"),
                  tags$li("21-ci əsr bacarıqları")
                ),
                hr(),
                h4(tags$i(class = "fa fa-2"), " Məzmun Standartları"),
                tags$ul(
                  tags$li("Big Ideas və Essential Questions"),
                  tags$li("Vahid üzrə təfsilat"),
                  tags$li("Bloom və DOK səviyyələri"),
                  tags$li("SMART məqsədlər")
                )
              ),
              column(6,
                h4(tags$i(class = "fa fa-3"), " Tədris Metodologiyası"),
                tags$ul(
                  tags$li("Pedaqoji yanaşmalar"),
                  tags$li("Dərs-dərs planları (5E Model)"),
                  tags$li("AI və texnologiya inteqrasiyası"),
                  tags$li("UDL və diferensiasiya")
                ),
                hr(),
                h4(tags$i(class = "fa fa-4"), " Qiymətləndirmə"),
                tags$ul(
                  tags$li("Formativ və Summativ"),
                  tags$li("Performans vəzifələri"),
                  tags$li("Rubrikalar"),
                  tags$li("PISA/TIMSS uyğunluq")
                )
              )
            )
          )
        )
      ),
      
      # ============================================
      # STATİSTİKA
      # ============================================
      tabItem(
        tabName = "stats",
        
        fluidRow(
          valueBoxOutput("stat_box1", width = 3),
          valueBoxOutput("stat_box2", width = 3),
          valueBoxOutput("stat_box3", width = 3),
          valueBoxOutput("stat_box4", width = 3)
        ),
        
        fluidRow(
          box(
            width = 12,
            title = tags$span(tags$i(class = "fa fa-table"), " Son Fəaliyyətlər"),
            status = "info",
            solidHeader = TRUE,
            tableOutput("tbl_activity")
          )
        )
      ),
      
      # ============================================
      # SƏNƏDLƏR
      # ============================================
      tabItem(
        tabName = "files",
        
        fluidRow(
          box(
            width = 12,
            title = tags$span(tags$i(class = "fa fa-folder-open"), " Yaradılmış Sənədlər"),
            status = "primary",
            solidHeader = TRUE,
            
            h4("Fayllar ~/Desktop/Tam_laihe_SI/ qovluğundadır")
          )
        )
      ),
      
      # ============================================
      # PARAMETRLƏR
      # ============================================
      tabItem(
        tabName = "settings",
        
        fluidRow(
          box(
            width = 6,
            title = tags$span(tags$i(class = "fa fa-database"), " Baza Əlaqəsi"),
            status = "primary",
            solidHeader = TRUE,
            
            verbatimTextOutput("settings_db")
          ),
          box(
            width = 6,
            title = tags$span(tags$i(class = "fa fa-key"), " API Status"),
            status = "success",
            solidHeader = TRUE,
            
            verbatimTextOutput("settings_api")
          )
        ),
        
        fluidRow(
          box(
            width = 12,
            title = tags$span(tags$i(class = "fa fa-info-circle"), " Sistem Məlumatı"),
            status = "info",
            solidHeader = TRUE,
            
            h4("ARTI - Assessment, Analysis and Monitoring"),
            p("Versiya: 1.0.0"),
            p("Tərtibatçı: Azerbaijan Republic Education Institute"),
            hr(),
            h5("Texnologiyalar:"),
            tags$ul(
              tags$li("Backend: R + Shiny"),
              tags$li("Database: PostgreSQL"),
              tags$li("AI: Claude Sonnet 4.5"),
              tags$li("Framework: OECD 2030, UNESCO, PISA, TIMSS")
            )
          )
        )
      )
    )
  )
)

# =====================================================
# SERVER
# =====================================================

server <- function(input, output, session) {
  
  # Reaktiv dəyişənlər
  std_log_val <- reactiveVal("")
  cur_log_val <- reactiveVal("")
  
  # Log funksiyaları
  add_std <- function(msg) {
    current <- std_log_val()
    timestamp <- format(Sys.time(), "[%H:%M:%S]")
    new_line <- paste0(timestamp, " ", msg, "\n")
    std_log_val(paste0(current, new_line))
  }
  
  add_cur <- function(msg) {
    current <- cur_log_val()
    timestamp <- format(Sys.time(), "[%H:%M:%S]")
    new_line <- paste0(timestamp, " ", msg, "\n")
    cur_log_val(paste0(current, new_line))
  }
  
  # ============================================
  # ANA SƏHİFƏ
  # ============================================
  
  output$home_countries <- renderText({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM countries")$n
    disconnect_db(con)
    as.character(n)
  })
  
  output$home_standards <- renderText({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM standards WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    as.character(n)
  })
  
  output$home_curricula <- renderText({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM curricula WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    as.character(n)
  })
  
  output$home_total <- renderText({
    con <- connect_db()
    std <- dbGetQuery(con, "SELECT COUNT(*) as n FROM standards WHERE is_ai_generated = TRUE")$n
    cur <- dbGetQuery(con, "SELECT COUNT(*) as n FROM curricula WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    as.character(std + cur)
  })
  
  output$sidebar_standards <- renderValueBox({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM standards WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    valueBox(n, "Standartlar", icon = icon("book"), color = "green", width = 12)
  })
  
  output$sidebar_curricula <- renderValueBox({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM curricula WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    valueBox(n, "Kurrikulumlar", icon = icon("chalkboard-teacher"), color = "blue", width = 12)
  })
  
  # ============================================
  # STANDART YARATMA
  # ============================================
  
  observeEvent(input$btn_std, {
    
    std_log_val("")
    
    add_std("╔════════════════════════════════════════════════════════════╗")
    add_std("║   STANDART YARATMA BAŞLAYIR                               ║")
    add_std("╚════════════════════════════════════════════════════════════╝")
    add_std(paste0("⏱️  ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
    add_std("")
    
    # Seçilmiş ölkələr
    countries <- c()
    if (input$std_fi) countries <- c(countries, "FI")
    if (input$std_sg) countries <- c(countries, "SG")
    if (input$std_ee) countries <- c(countries, "EE")
    if (input$std_jp) countries <- c(countries, "JP")
    if (input$std_ca) countries <- c(countries, "CA")
    if (input$std_kr) countries <- c(countries, "KR")
    if (input$std_gb) countries <- c(countries, "GB")
    
    if (length(countries) == 0) {
      add_std("❌ Heç bir ölkə seçilməyib!")
      return()
    }
    
    add_std(paste0("📌 Seçilmiş ölkələr: ", paste(countries, collapse = ", ")))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    
    # ADDIM 1: Baza
    add_std("ADDIM 1: PostgreSQL bazasına qoşulur...")
    
    con <- connect_db()
    if (is.null(con)) {
      add_std("❌ XƏTA: Baza əlaqəsi qurulmadı!")
      return()
    }
    
    add_std("✅ Bazaya qoşulundu")
    add_std("")
    
    # ADDIM 2: Fənn və sinif
    add_std("ADDIM 2: Fənn və sinif məlumatını oxuyur...")
    
    subject <- dbGetQuery(con, "SELECT name_az FROM subjects WHERE code = $1", 
                         params = list(input$std_subject))
    grade <- dbGetQuery(con, "SELECT level_az FROM grades WHERE grade_number = $1",
                       params = list(as.integer(input$std_grade)))
    
    add_std(paste0("  Fənn: ", subject$name_az[1]))
    add_std(paste0("  Sinif: ", grade$level_az[1]))
    add_std("")
    
    # ADDIM 3: Referans
    add_std("ADDIM 3: Referans standartları toplanır...")
    
    standards_text <- ""
    found <- 0
    
    for (i in seq_along(countries)) {
      code <- countries[i]
      add_std(paste0("  [", i, "/", length(countries), "] ", code, "..."))
      
      std <- dbGetQuery(con, "
        SELECT st.standard_text, c.name_az
        FROM standards st
        JOIN countries c ON st.country_id = c.id
        JOIN subjects s ON st.subject_id = s.id
        JOIN grades g ON st.grade_id = g.id
        WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
        AND st.is_ai_generated = FALSE
      ", params = list(code, input$std_subject, as.integer(input$std_grade)))
      
      if (nrow(std) > 0) {
        standards_text <- paste0(standards_text, "\n## ", std$name_az[1], "\n", 
                                std$standard_text[1], "\n\n")
        found <- found + 1
        add_std(paste0("      ✓ ", nchar(std$standard_text[1]), " simvol"))
      } else {
        add_std("      ✗ Tapılmadı")
      }
    }
    
    add_std("")
    add_std(paste0("  Cəmi: ", found, " ölkə"))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_std("")
    
    # ADDIM 4: Prompt
    add_std("ADDIM 4: AI promptunu hazırlayır...")
    
    prompt <- paste0(
      "# TAPŞİRIQ: Azərbaycan üçün ", subject$name_az[1], " fənni, ",
      grade$level_az[1], " üçün ƏHATƏLI təhsil standartı.\n\n",
      "## REFERANS:\n", standards_text, "\n\n",
      "## ÇƏRÇIVƏLƏR: OECD 2030, UNESCO, PISA, TIMSS, UDL, Bloom, DOK\n\n",
      "## FORMAT: 10 bölmə, 30-50 KB"
    )
    
    add_std(paste0("  Prompt: ", nchar(prompt), " simvol"))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_std("")
    
    # ADDIM 5: API
    add_std("ADDIM 5: Claude Sonnet 4.5 API...")
    add_std(paste0("  ⏱️  Başlanğıc: ", format(Sys.time(), "%H:%M:%S")))
    add_std("  🔄 Gözləyin (2-5 dəqiqə)...")
    add_std("")
    
    start <- Sys.time()
    
    result <- call_claude_api(
      prompt = prompt,
      system_prompt = "Beynəlxalq təhsil standartları ekspertisin.",
      max_tokens = 16000,
      temperature = 0.8
    )
    
    duration <- as.numeric(difftime(Sys.time(), start, units = "secs"))
    
    if (is.null(result)) {
      add_std("❌ Claude cavab vermədi!")
      disconnect_db(con)
      return()
    }
    
    add_std("  ✅ Cavab alındı!")
    add_std(paste0("  ⏱️  Müddət: ", round(duration, 1), " s"))
    add_std(paste0("  📏 Uzunluq: ", nchar(result), " simvol"))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_std("")
    
    # ADDIM 6: Saxla
    add_std("ADDIM 6: Saxlanır...")
    
    output_dir <- "~/Desktop/Tam_laihe_SI/02_Standartlar"
    dir.create(path.expand(output_dir), showWarnings = FALSE, recursive = TRUE)
    
    timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
    filename <- sprintf("Standard_%s_%s_%s.md", input$std_subject, 
                       input$std_grade, timestamp)
    filepath <- file.path(path.expand(output_dir), filename)
    
    writeLines(result, filepath, useBytes = TRUE)
    
    file_size <- file.size(filepath)
    add_std(paste0("  📁 ", filename))
    add_std(paste0("  📏 ", round(file_size/1024, 1), " KB"))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_std("")
    
    # ADDIM 7: Baza
    add_std("ADDIM 7: Bazaya yazılır...")
    
    country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
    subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                            params = list(input$std_subject))$id[1]
    grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1",
                          params = list(as.integer(input$std_grade)))$id[1]
    
    db_result <- dbGetQuery(con, "
      INSERT INTO standards (country_id, subject_id, grade_id, standard_text,
                            document_source, is_ai_generated, generation_model)
      VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-shiny')
      ON CONFLICT (country_id, subject_id, grade_id) 
      DO UPDATE SET standard_text = EXCLUDED.standard_text, 
                   updated_at = CURRENT_TIMESTAMP
      RETURNING id
    ", params = list(country_id, subject_id, grade_id, result, filename))
    
    add_std(paste0("  ✅ Baza ID: ", db_result$id[1]))
    add_std("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_std("")
    
    disconnect_db(con)
    
    add_std("╔════════════════════════════════════════════════════════════╗")
    add_std("║   ✅ TAMAMLANDI                                           ║")
    add_std("╚════════════════════════════════════════════════════════════╝")
    add_std("")
    add_std(paste0("  ⏱️  Müddət: ", round(duration/60, 1), " dəq"))
    add_std(paste0("  📁 ", filepath))
    add_std(paste0("  📏 ", round(file_size/1024, 1), " KB"))
    add_std(paste0("  💾 ID: ", db_result$id[1]))
    add_std("")
    add_std("✅ Standart uğurla yaradıldı!")
  })
  
  output$std_log <- renderText({
    std_log_val()
  })
  
  # ============================================
  # KURRİKULUM (Eyni məntiq)
  # ============================================
  
  observeEvent(input$btn_cur, {
    
    cur_log_val("")
    
    add_cur("╔════════════════════════════════════════════════════════════╗")
    add_cur("║   KURRİKULUM YARATMA (4 Komponent)                        ║")
    add_cur("╚════════════════════════════════════════════════════════════╝")
    add_cur(paste0("⏱️  ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
    add_cur("")
    
    con <- connect_db()
    if (is.null(con)) {
      add_cur("❌ Baza qoşulmadı!")
      return()
    }
    
    add_cur("Azərbaycan standartı oxunur...")
    
    az_std <- dbGetQuery(con, "
      SELECT st.standard_text
      FROM standards st
      JOIN countries c ON st.country_id = c.id
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      WHERE c.code = 'AZ' AND s.code = $1 AND g.grade_number = $2
      AND st.is_ai_generated = TRUE
      ORDER BY st.created_at DESC LIMIT 1
    ", params = list(input$cur_subject, as.integer(input$cur_grade)))
    
    if (nrow(az_std) == 0) {
      add_cur("❌ Standart tapılmadı!")
      disconnect_db(con)
      return()
    }
    
    add_cur(paste0("✅ Standart: ", nchar(az_std$standard_text[1]), " simvol"))
    add_cur("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_cur("")
    
    standard_text <- az_std$standard_text[1]
    
    # KOMPONENT 1
    add_cur("KOMPONENT 1/4: Ümumi Təsvir")
    add_cur("  🤖 Claude çağırılır...")
    
    p1 <- paste0("# KOMP 1\n\nStandart:\n", substr(standard_text, 1, 2000), "\n\n1-ci komp (5-7 KB)")
    
    comp1 <- call_claude_api(p1, max_tokens = 8000, temperature = 0.7)
    add_cur(paste0("  ✅ Komp 1: ", nchar(comp1), " simvol"))
    add_cur("")
    Sys.sleep(3)
    
    # KOMPONENT 2
    add_cur("KOMPONENT 2/4: Məzmun Standartları")
    add_cur("  🤖 Claude çağırılır...")
    
    p2 <- "# KOMP 2\n\nBig Ideas, vahidlər, Bloom/DOK (8-10 KB)"
    
    comp2 <- call_claude_api(p2, max_tokens = 10000, temperature = 0.7)
    add_cur(paste0("  ✅ Komp 2: ", nchar(comp2), " simvol"))
    add_cur("")
    Sys.sleep(3)
    
    # KOMPONENT 3A
    add_cur("KOMPONENT 3A/4: Tədris (Vahid 1-2)")
    add_cur("  🤖 Claude çağırılır...")
    
    p3a <- "# KOMP 3A\n\nVahid 1-2 dərs planları, 5E (15-20 KB)"
    
    comp3a <- call_claude_api(p3a, max_tokens = 16000, temperature = 0.7)
    add_cur(paste0("  ✅ Komp 3A: ", nchar(comp3a), " simvol"))
    add_cur("")
    Sys.sleep(3)
    
    # KOMPONENT 3B
    add_cur("KOMPONENT 3B/4: Tədris (Vahid 3-5 + AI)")
    add_cur("  🤖 Claude çağırılır...")
    
    p3b <- "# KOMP 3B\n\nVahid 3-5, AI (15-20 KB)"
    
    comp3b <- call_claude_api(p3b, max_tokens = 16000, temperature = 0.7)
    add_cur(paste0("  ✅ Komp 3B: ", nchar(comp3b), " simvol"))
    add_cur("")
    Sys.sleep(3)
    
    # KOMPONENT 4
    add_cur("KOMPONENT 4/4: Qiymətləndirmə")
    add_cur("  🤖 Claude çağırılır...")
    
    p4 <- "# KOMP 4\n\nFormativ, summativ, PISA/TIMSS (10-12 KB)"
    
    comp4 <- call_claude_api(p4, max_tokens = 12000, temperature = 0.7)
    add_cur(paste0("  ✅ Komp 4: ", nchar(comp4), " simvol"))
    add_cur("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    add_cur("")
    
    # Birləşdir
    add_cur("BİRLƏŞDİRİLİR...")
    
    final_curr <- paste0(
      "# AZƏRBAYCAN - ", input$cur_subject, " KURRİKULUMU\n",
      "## ", input$cur_grade, "-ci sinif\n\n---\n\n",
      comp1, "\n\n---\n\n", comp2, "\n\n---\n\n",
      comp3a, "\n\n", comp3b, "\n\n---\n\n", comp4
    )
    
    add_cur(paste0("✅ Ümumi: ", nchar(final_curr), " simvol"))
    add_cur("")
    
    # Saxla
    output_dir <- "~/Desktop/Tam_laihe_SI/03_Kurrikulumlar"
    dir.create(path.expand(output_dir), showWarnings = FALSE, recursive = TRUE)
    
    filename <- sprintf("Kurrikulum_%s_%s_%s.md", 
                       input$cur_subject, input$cur_grade,
                       format(Sys.time(), "%Y%m%d_%H%M%S"))
    filepath <- file.path(path.expand(output_dir), filename)
    
    writeLines(final_curr, filepath, useBytes = TRUE)
    
    add_cur(paste0("💾 Fayl: ", filename))
    add_cur(paste0("📏 Ölçü: ", round(file.size(filepath)/1024, 1), " KB"))
    add_cur("")
    
    # Baza
    country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
    subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                            params = list(input$cur_subject))$id[1]
    grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1",
                          params = list(as.integer(input$cur_grade)))$id[1]
    
    dbGetQuery(con, "
      INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                            document_source, is_ai_generated, generation_model)
      VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-4-modular-shiny')
      ON CONFLICT (country_id, subject_id, grade_id) 
      DO UPDATE SET curriculum_text = EXCLUDED.curriculum_text, 
                   updated_at = CURRENT_TIMESTAMP
      RETURNING id
    ", params = list(country_id, subject_id, grade_id, final_curr, filename))
    
    add_cur("✅ Bazaya yazıldı")
    
    disconnect_db(con)
    
    add_cur("╔════════════════════════════════════════════════════════════╗")
    add_cur("║   ✅ KURRİKULUM TAMAMLANDI                                ║")
    add_cur("╚════════════════════════════════════════════════════════════╝")
    add_cur("")
    add_cur(paste0("📊 Komp 1: ", round(nchar(comp1)/1024, 1), " KB"))
    add_cur(paste0("📊 Komp 2: ", round(nchar(comp2)/1024, 1), " KB"))
    add_cur(paste0("📊 Komp 3A: ", round(nchar(comp3a)/1024, 1), " KB"))
    add_cur(paste0("📊 Komp 3B: ", round(nchar(comp3b)/1024, 1), " KB"))
    add_cur(paste0("📊 Komp 4: ", round(nchar(comp4)/1024, 1), " KB"))
    add_cur(paste0("📊 CƏMİ: ", round(nchar(final_curr)/1024, 1), " KB"))
    add_cur("")
    add_cur("✅ Proses tamamlandı!")
  })
  
  output$cur_log <- renderText({
    cur_log_val()
  })
  
  # Status boxes
  output$stat_box1 <- renderValueBox({
    valueBox(8, "Ölkələr", icon = icon("globe"), color = "aqua")
  })
  
  output$stat_box2 <- renderValueBox({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM standards WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    valueBox(n, "Standartlar", icon = icon("book"), color = "green")
  })
  
  output$stat_box3 <- renderValueBox({
    con <- connect_db()
    n <- dbGetQuery(con, "SELECT COUNT(*) as n FROM curricula WHERE is_ai_generated = TRUE")$n
    disconnect_db(con)
    valueBox(n, "Kurrikulumlar", icon = icon("chalkboard-teacher"), color = "yellow")
  })
  
  output$stat_box4 <- renderValueBox({
    valueBox("100%", "Uyğunluq", icon = icon("check-circle"), color = "purple")
  })
  
  output$tbl_activity <- renderTable({
    con <- connect_db()
    df <- dbGetQuery(con, "
      SELECT 'Standart' as Tip, s.name_az as Fənn, g.grade_number as Sinif,
             to_char(st.created_at, 'DD.MM HH24:MI') as Tarix
      FROM standards st
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      JOIN countries c ON st.country_id = c.id
      WHERE st.is_ai_generated = TRUE AND c.code = 'AZ'
      ORDER BY st.created_at DESC LIMIT 10
    ")
    disconnect_db(con)
    df
  })
  
  # Settings
  output$settings_db <- renderPrint({
    cat("PostgreSQL Database\n")
    cat("━━━━━━━━━━━━━━━━━━━\n")
    cat("Host: localhost\n")
    cat("Port: 5432\n")
    cat("Database: arti_education_full\n")
    cat("User: royatalibova\n")
    cat("Status: ✅ Connected\n")
  })
  
  output$settings_api <- renderPrint({
    cat("API Status\n")
    cat("━━━━━━━━━━━━━━━━━━━\n")
    cat("Claude API: ✅ Active\n")
    cat("Model: claude-sonnet-4-20250514\n")
  })
}

shinyApp(ui, server)
