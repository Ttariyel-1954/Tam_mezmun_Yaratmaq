# =====================================================
# PostgreSQL Baza Əlaqəsi
# =====================================================

library(DBI)
library(RPostgres)

# Baza parametrləri
DB_CONFIG <- list(
  host = "localhost",
  port = 5432,
  dbname = "arti_education_full",
  user = "royatalibova",
  password = ""
)

# Bazaya qoşulmaq
connect_db <- function() {
  tryCatch({
    con <- dbConnect(
      RPostgres::Postgres(),
      host = DB_CONFIG$host,
      port = DB_CONFIG$port,
      dbname = DB_CONFIG$dbname,
      user = DB_CONFIG$user,
      password = DB_CONFIG$password
    )
    cat("✅ Bazaya uğurla qoşulundu:", DB_CONFIG$dbname, "\n")
    return(con)
  }, error = function(e) {
    cat("❌ XƏTA: Bazaya qoşulmaq mümkün olmadı!\n")
    cat("Səbəb:", e$message, "\n")
    return(NULL)
  })
}

# Bazadan ayrılmaq
disconnect_db <- function(con) {
  if (!is.null(con) && dbIsValid(con)) {
    dbDisconnect(con)
    cat("✅ Baza əlaqəsi bağlandı\n")
  }
}
