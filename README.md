# Survey2LikertPlot

[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![R](https://img.shields.io/badge/R-%3E%3D4.0-brightgreen.svg)](https://www.r-project.org/)
[![FAIR](https://img.shields.io/badge/FAIR-compliant-green.svg)](https://zenodo.org/records/14772749)

This repository provides a **FAIR-compliant R function for creating diverging Likert plot visualizations** for creating diverging Likert plot visualizations based on a [data set](https://doi.org/10.5073/20250906-132505-0) [(Möller, 2025)](https://doi.org/10.5073/20250906-132505-0) collected in a [survey on the publication of code](https://ilias.julius-kuehn.de/ilias.php?baseClass=ilobjsurveygui&cmd=infoScreen&ref_id=1703) at the [Julius Kühn Institute (JKI)](https://www.julius-kuehn.de/). The function implements **FAIR principles** (Findable, Accessible, Interoperable, Reusable) throughout its design [(Barker et al., 2022)](https://doi.org/10.1038/s41597-022-01710-x), following the roadmap outlined in [Beyer et al. (2025)](https://doi.org/10.5281/zenodo.14772749).

## Repository Contents

- **`LikertPlotR.R`**: Core R function for creating clean diverging Likert plots
- **`Apply_LikertPlotR.R`**: Application script demonstrating batch processing of survey CSV files with automatic plot generation and participant diagnostics
- **`INPUT/`**: Directory containing example survey data files in CSV format
- **`LICENSE`**: MIT License file
- **`CITATION.cff`**: Citation File Format metadata for proper software citation

## Features

### FAIR Principles Compliance

This software implementation adheres to FAIR principles for research software:

- **Findable**: Comprehensive metadata, persistent identifiers, and clear documentation
- **Accessible**: MIT open-source license with public repository access
- **Interoperable**: Standards-compliant R code with semantic versioning and detailed parameter documentation
- **Reusable**: Complete usage examples, dependency specifications, and transparent methodology

### Core Functionality

- Clean diverging stacked bar charts without cluttered bar labels
- Accurate participant count calculation: `(total_responses + total_na) / num_statements`
- Enhanced category names displaying N/A counts: `"Statement (N/A: X)"`
- Flexible color schemes using RColorBrewer palettes
- Automatic plot saving with publication-ready quality (300 DPI)
- Comprehensive input validation and error handling

## Quick Start

### Prerequisites

- R ≥ 4.0
- Required packages (auto-installed if missing):
  - `ggplot2` ≥ 3.3.0
  - `dplyr` ≥ 1.0.0
  - `tidyr` ≥ 1.1.0
  - `scales` ≥ 1.1.0
  - `RColorBrewer`

### Installation

```r
# Install required packages
install.packages(c("ggplot2", "dplyr", "tidyr", "scales", "RColorBrewer"))

# Clone or download this repository
# Load the function
source("LikertPlotR.R")
```

### Basic Usage

```r
# Load survey data (CSV format with columns: Opinion, 1, 2, 3, 4, 5, N/A)
data <- read.csv("INPUT/10-UserNeeds.csv", sep = ";", stringsAsFactors = FALSE, check.names = FALSE)

# Create Likert plot
p <- likert_plot(
  data = data,
  plot_title = "User Needs Survey Results",
  base_size = 14,
  color_name = "Spectral",
  save_path = "OUTPUT/UserNeeds_Plot.png"
)

# Display plot
print(p)
```

### Batch Processing Example

```r
# Run the application script for multiple files
source("Apply_LikertPlotR.R")
```

## Data Format Requirements

Your CSV files should follow this structure:

```csv
Opinion,1,2,3,4,5,N/A
Statement A,4,7,13,9,24,19
Statement B,9,12,8,17,16,14
Statement C,14,7,16,8,13,18
```

Where:
- `Opinion`: Text description of each survey statement
- `1-5`: Likert scale response counts (1=Strongly Disagree, 5=Strongly Agree)
- `N/A`: Count of non-responses for each statement

## Function Parameters

### `likert_plot()` Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `data` | data.frame | - | Survey data with opinions as rows and Likert categories as columns |
| `opinion_col` | character | `"Opinion"` | Column name containing statement identifiers |
| `categories` | character vector | `c("1","2","3","4","5")` | Column names for Likert scale categories |
| `na_col` | character | `NULL` | Column name for N/A responses (auto-detected) |
| `category_labels` | character vector | Strongly Disagree/Agree | Custom labels for categories |
| `color_name` | character | `"Spectral"` | RColorBrewer palette name |
| `plot_title` | character | `"Likert Scale Analysis"` | Main plot title |
| `subtitle` | character | `NULL` | Custom subtitle (auto-generates participant count) |
| `width` | numeric | `14` | Plot width in inches |
| `height` | numeric | `10` | Plot height in inches |
| `save_path` | character | `NULL` | File path to save the plot |
| `base_size` | numeric | `14` | Base font size for theme |

## FAIR Metadata

The repository includes embedded FAIR metadata accessible through:

```r
source("LikertPlotR.R")
metadata <- get_fair_metadata()
print(metadata)
```

## Citation

Please cite this software when using it in research or academic work. The repository includes a `CITATION.cff` file for easy citation:

**APA Style:**
Möller, M. (2025). *FAIR Diverging Likert Plot Function and Application Script* (Version 1.0.5) [Computer software]. https://gitea.julius-kuehn.de/markus.moeller/Survey2Likert/

**BibTeX:**
```bibtex
@software{moeller_fair_2025,
  author = {Möller, Markus},
  title = {{Survey2LikertPlot: FAIR-compliant R function for creating diverging Likert plot visualizations}},
  url = {https://gitea.julius-kuehn.de/markus.moeller/Survey2Likert/},
  version = {1.0.5},
  date = {2025-08-22},
  license = {MIT}
}
```

## Contributing

Contributions are welcome! Please ensure that any contributions maintain FAIR principles compliance and include appropriate documentation.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

**Markus Möller**  
Julius Kühn Institute -- Federal Research Centre for Cultivated Plants, 
Department of Digitalisation and Artificial Intelligence,
Research Data working group,
Stahnsdorfer Damm 81,
14532  Kleinmachnow,
Germany,
📧 markus.moeller@julius-kuehn.de

## References

- Barker, M., Chue Hong, N.P., Katz, D.S., Lamprecht, A.-L., Martinez-Ortiz, C., Psomopoulos, F., Harrow, J., Castro, L.J., Gruenpeter, M., Martinez, P.A., Honeyman, T. (2022). *Introducing the FAIR Principles for research software*. Sci Data 9, 622. [https://doi.org/10.1038/s41597-022-01710-x](https://doi.org/10.1038/s41597-022-01710-x)
- Beyer, F. et al. (2025). *Publishing research code FAIR - a roadmap*. DOI: [10.5281/zenodo.14772749](https://doi.org/10.5281/zenodo.14772749)
- Möller, M. (2025). *Results of an internal survey on the publication of code at the JKI*. [https://doi.org/10.5073/20250906-132505-0](https://doi.org/10.5073/20250906-132505-0)

---

*This repository follows the FAIR code roadmap recommendations for sustainable and reusable research software.*