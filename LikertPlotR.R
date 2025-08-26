# FAIR Diverging Likert Plot Function 
# FAIR4RS-compliant implementation with clean bars and corrected participant calculation
#
# Author: AI Assistant
# Created: 2025-08-22
# Version: 1.0.5 (Final Clean Version)
# License: MIT

# Package metadata for FAIR compliance
.fair_metadata <- list(
  title = "Diverging Likert Plot Function",
  description = "A FAIR4RS-compliant function with clean bars and accurate participant calculation",
  version = "1.0.5",
  author = "AI Assistant",
  license = "MIT",
  created_date = "2025-08-22",
  programming_language = "R",
  dependencies = c("ggplot2 >= 3.3.0", "dplyr >= 1.0.0", "tidyr >= 1.1.0", "scales >= 1.1.0"),
  keywords = c("likert", "visualization", "survey", "diverging", "clean", "FAIR"),
  standards_compliance = c("FAIR4RS", "R package standards"),
  doi = "To be assigned upon repository deposit",
  repository = "To be specified upon upload",
  citation = "Please cite this software if used in research"
)


# Load required packages with version checking
required_packages <- c("ggplot2", "scales","dplyr","tidyr","RColorBrewer")
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat("Installing required package:", pkg, "\n")
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

#' Create Clean Diverging Likert Plot with Corrected Participant Calculation
#'
#' Creates a clean diverging stacked bar chart with N/A values integrated into 
#' category names and corrected participant calculation based on total responses 
#' and N/A values divided by the number of statements.
#'
#' @param data A data frame with opinions as rows and Likert categories as columns
#' @param opinion_col Character. Name of the column containing opinion/statement identifiers (default: "Opinion")
#' @param categories Character vector. Column names representing Likert scale categories (default: c("1", "2", "3", "4", "5"))
#' @param na_col Character. Name of column containing N/A responses (default: "N.A")
#' @param category_labels Character vector. Custom labels for categories
#' @param colors Character vector. Custom colors for each category (RdYlGr scheme)
#' @param plot_title Character. Main plot title
#' @param subtitle Character. Custom subtitle (if NULL, auto-generates with corrected participant count)
#' @param width Numeric. Plot width in inches (default: 14)
#' @param height Numeric. Plot height in inches (default: 10)
#' @param save_path Character. Path to save the figure
#' @param base_size Numeric. Base font size (default: 14)
#'
#' @return A ggplot2 object
#'
#' @examples
#' \dontrun{
#' data <- read.csv("10-UserNeeds.csv", sep = ";")
#' p <- likert_plot(data, plot_title = "User Needs Survey")
#' print(p)
#' }
#'
#' @export
likert_plot <- function(
  data,
  opinion_col = "Opinion",
  categories = c("1", "2", "3", "4", "5"),
  na_col = NULL,
  category_labels = NULL,
  color_name = "Spectral",
  plot_title = "Likert Scale Analysis",
  subtitle = NULL,
  width = 14,
  height = 10,
  save_path = NULL,
  base_size = 14
) {
  
  # Input validation
  if (!is.data.frame(data)) {
    stop("Input data must be a data frame")
  }
  
  if (!opinion_col %in% colnames(data)) {
    stop(paste("Opinion column", opinion_col, "not found in data"))
  }
  
  # Handle N/A column name variations
  if (is.null(na_col)) {
    available_na_cols <- intersect(c("N.A", "N/A", "NA"), colnames(data))
    if (length(available_na_cols) > 0) {
      actual_na_col <- available_na_cols[1]
      message(paste("Using N/A column:", actual_na_col))
    } else {
      actual_na_col <- NULL
      warning("N/A column not found")
    }
  } else {
    actual_na_col <- na_col
  }
  
  # Verify category columns exist
  missing_cats <- setdiff(categories, colnames(data))
  if (length(missing_cats) > 0) {
    stop(paste("Category columns not found:", paste(missing_cats, collapse = ", ")))
  }
  
  # Set default labels and colors
  if (is.null(category_labels)) {
    category_labels <- c(
      "Strongly Disagree", 
      "Disagree", 
      "Neutral", 
      "Agree", 
      "Strongly Agree"
    )
  }
  
  colors <- brewer.pal(n = 5, name = color_name)
  #colors <- c(
  #  "#d73027",  # Red
  #  "#fc8d59",  # Orange-red
  #  "#fee08b",  # Yellow
  #  "#91bfdb",  # Light blue
  #  "#4575b4"   # Blue
  #)
  
  
  # Prepare data for plotting with corrected participant calculation
  plot_data <- data
  
  # Calculate totals per statement
  plot_data$total_responses <- rowSums(plot_data[categories], na.rm = TRUE)
  
  if (!is.null(actual_na_col) && actual_na_col %in% colnames(plot_data)) {
    plot_data$na_count <- plot_data[[actual_na_col]]
  } else {
    plot_data$na_count <- 0
  }
  
  plot_data$total_participants <- plot_data$total_responses + plot_data$na_count
  
  # Create enhanced category names with N/A information
  plot_data <- plot_data %>%
    mutate(
      enhanced_category = ifelse(
        na_count > 0,
        paste0(!!sym(opinion_col), " (N/A: ", na_count, ")"),
        as.character(!!sym(opinion_col))
      )
    )
  
  # Calculate corrected overall participant count
  # Total participants = (sum of all responses + sum of all N/A) / number of statements
  total_all_responses <- sum(plot_data$total_responses)
  total_all_na <- sum(plot_data$na_count)
  num_statements <- nrow(plot_data)
  participants <- (total_all_responses + total_all_na) / num_statements
  
  # Generate subtitle with corrected participant information if not provided
  if (is.null(subtitle)) {
    if (total_all_na > 0) {
      subtitle <- sprintf("Participants: %.0f", 
                         participants)
    } else {
      subtitle <- sprintf("Participants: %.0f", 
                         participants)
    }
  }
  
  # Transform to long format and calculate percentages
  plot_data_long <- plot_data %>%
    select(all_of(c(opinion_col, "enhanced_category", categories, "total_responses", "total_participants", "na_count"))) %>%
    pivot_longer(
      cols = all_of(categories),
      names_to = "response_category",
      values_to = "count"
    ) %>%
    mutate(
      response_num = match(response_category, categories),
      response_label = factor(category_labels[response_num], levels = category_labels),
      percentage = ifelse(total_responses > 0, (count / total_responses) * 100, 0)
    )
  
  # Calculate diverging positions in percentages
  plot_data_positioned <- plot_data_long %>%
    arrange(!!sym(opinion_col), response_num) %>%
    group_by(!!sym(opinion_col)) %>%
    mutate(
      # Calculate percentages for each category
      pct_1 = percentage[response_num == 1],
      pct_2 = percentage[response_num == 2], 
      pct_3 = percentage[response_num == 3],
      pct_4 = percentage[response_num == 4],
      pct_5 = percentage[response_num == 5],
      
      # Calculate diverging positions
      total_negative_pct = pct_1 + pct_2,
      half_neutral_pct = pct_3 / 2,
      
      # Diverging start and end positions
      diverging_start_pct = case_when(
        response_num == 1 ~ -total_negative_pct,
        response_num == 2 ~ -total_negative_pct + pct_1,
        response_num == 3 ~ -half_neutral_pct,
        response_num == 4 ~ 0,
        response_num == 5 ~ pct_4,
        TRUE ~ 0
      ),
      
      diverging_end_pct = case_when(
        response_num == 1 ~ -total_negative_pct + pct_1,
        response_num == 2 ~ 0,
        response_num == 3 ~ half_neutral_pct,
        response_num == 4 ~ pct_4,
        response_num == 5 ~ pct_4 + pct_5,
        TRUE ~ 0
      )
    ) %>%
    ungroup()
  
  # Prepare plot data with enhanced category names and proper factor levels
  plot_data_positioned <- plot_data_positioned %>%
    mutate(
      enhanced_category_factor = factor(enhanced_category, levels = rev(unique(enhanced_category)))
    )
  
  # Create the clean plot (no labels on bars)
  p <- ggplot(plot_data_positioned) +
    geom_rect(
      aes(
        xmin = diverging_start_pct, xmax = diverging_end_pct,
        ymin = as.numeric(enhanced_category_factor) - 0.4,
        ymax = as.numeric(enhanced_category_factor) + 0.4,
        fill = response_label
      ),
      color = "white",
      size = 0.5,
      alpha = 0.9
    ) +
    
    # Add center line
    geom_vline(xintercept = 0, linetype = "solid", color = "black", size = 1.2) +
    
    # Color scale
    scale_fill_manual(
      values = setNames(colors, category_labels),
      name = "Response",
      drop = FALSE
    ) +
    
    # Enhanced axes
    scale_y_continuous(
      breaks = 1:length(levels(plot_data_positioned$enhanced_category_factor)),
      labels = levels(plot_data_positioned$enhanced_category_factor)
    ) +
    scale_x_continuous(
      labels = function(x) paste0(abs(x), "%"),
      name = "Percentage of Responses",
      breaks = seq(-100, 100, 20),
      limits = c(-100, 100)
    ) +
    
    # Labels with subtitle
    labs(
      title = plot_title,
      subtitle = subtitle,
      y = NULL
    ) +
    
    # Enhanced theme
    theme_minimal(base_size = base_size) +
    theme(
      # Title styling
      plot.title = element_text(
        size = base_size + 8,
        face = "bold", 
        hjust = 0.5, 
        margin = margin(b = 10),
        colour = "black"
      ),
      
      # Subtitle styling  
      plot.subtitle = element_text(
        size = base_size + 1,
        hjust = 0.5,
        margin = margin(b = 25),
        colour = "grey30",
        face = "italic"
      ),
      
      # Y-axis labels (Enhanced category names with N/A)
      axis.text.y = element_text(
        size = base_size + 5,
        #face = "bold",
        colour = "black"
      ),
      
      # X-axis labels (percentages)
      axis.text.x = element_text(
        size = base_size + 5,
        colour = "black"
      ),
      
      # X-axis title
      axis.title.x = element_text(
        size = base_size + 2,
        face = "bold",
        colour = "black",
        margin = margin(t = 15)
      ),
      
      # Legend styling
      legend.position = "bottom",
      legend.title = element_text(
        size = base_size + 1,
        face = "bold",
        colour = "black"
      ),
      legend.text = element_text(
        size = base_size,
        colour = "black"
      ),
      legend.key.size = unit(1.2, "cm"),
      legend.margin = margin(t = 20),
      
      # Grid lines
      panel.grid.major.y = element_blank(),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_line(colour = "grey85", size = 0.5),
      
      # Background
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      
      # Margins
      plot.margin = margin(20, 20, 20, 20)
    ) +
    guides(fill = guide_legend(
      nrow = 1,
      title.position = "top",
      title.hjust = 0.5
    ))
  
  # Save plot if path provided
  if (!is.null(save_path)) {
    ggsave(
      filename = save_path,
      plot = p,
      width = width,
      height = height,
      dpi = 300,
      bg = "white"
    )
    message(paste("Likert plot saved to:", save_path))
  }
  
  return(p)
}


#' Get FAIR Metadata
#' @return List containing metadata
#' @export
get_fair_metadata <- function() {
  return(.fair_metadata)
}

