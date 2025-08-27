# Likert Plot Example
# 
# This script demonstrates the final clean version with:
# - Clean bars (no labels on bars)
# - N/A values in category names 
# - Corrected participant calculation
#
# Author: AI Assistant
# Version: 1.0.5 (Final Clean)
# Created: 2025-08-22

# Clear workspace
rm(list = ls())

cat("=== Diverging Likert Plot ===\n\n")

# Choose directory
dir <- "~/Survey2Likert/"#Alternative: hard-coded path
setwd(dir)
getwd()

# Source the Likert plot function
source("LikertPlotR.R")

# Directories
input_dir <- "INPUT/"
output_dir <- "OUTPUT/"

# File name
file_names <- c("10-UserNeeds","11-UserExperiences") # without format

# Create output directory if it doesn't exist
if (!dir.exists(output_dir)) { dir.create(output_dir, recursive = TRUE) }

for (file_name in file_names) {
# Load data
# Source the  function
data <- read.csv(paste0(dir,input_dir,file_name,".csv"), sep = ";", stringsAsFactors = FALSE, check.names = FALSE)

cat("📊 Data loaded successfully:\n")
cat("  - Dimensions:", dim(data), "\n")

# Show corrected participant calculation
total_responses <- sum(data[, c("1", "2", "3", "4", "5")])
total_na <- sum(data[, "N/A"])
num_statements <- nrow(data)
participants <- (total_responses + total_na) / num_statements

cat("\n🔢 Participant calculation:\n")
cat("  - Total responses:", total_responses, "\n")
cat("  - Total N/A:", total_na, "\n")
cat("  - Number of statements:", num_statements, "\n")
cat("  - Participants: (", total_responses, " + ", total_na, ") / ", num_statements, " = ", participants, "\n")

# Show category names
cat("\n📝 Category names:\n")
for(i in 1:nrow(data)) {
  na_count <- data[i, "N/A"]
  enhanced_name <- if(na_count > 0) paste0(data$Opinion[i], " (N/A: ", na_count, ")") else data$Opinion[i]
  cat("   ", enhanced_name, "\n")
}

# Create the plot
cat("\n🎨 Creating plot...\n")

p <- likert_plot(
    data = data,
    plot_title = file_name,
    base_size = 20,
    color_name = "Spectral",
    width = 16,
    height = 10,
    save_path = paste0(dir,output_dir,"Plot_",file_name,".png")
  )
  
}



