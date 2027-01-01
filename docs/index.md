# Web Mining and Applied NLP Project Report

Web Mining and Applied NLP | Project 05 | Example Report

## Example Project

### Overview

This project introduces web document acquisition
and structured information extraction from HTML.

The objective is to retrieve an HTML document,
validate its structure,
extract meaningful text and metadata,
and persist the results for analysis.

The project extends the EVTL architecture
introduced in Module 4
from structured JSON API responses
to semi-structured HTML documents.

### Tools and Methods

The project uses:

- Python for pipeline orchestration and processing.
- Requests for retrieving HTML documents.
- BeautifulSoup for parsing and inspecting HTML.
- HTML selectors for locating document content.
- Validation checks for confirming required elements.
- Pandas for structured data transformation.
- CSV for persistent output.
- Logging for execution records.
- Ruff, ty, and pytest for code verification.
- Zensical and GitHub Pages for published documentation.

The example retrieves an academic paper's
abstract page from arXiv.

The pipeline implements four stages:

- **Extract** - retrieve HTML and preserve the source document.
- **Validate** - verify that required document elements exist.
- **Transform** - extract metadata and calculate derived fields.
- **Load** - save the structured results to a CSV file.

The Transform stage extracts fields including
the paper title, authors, abstract,
subject categories, and submission information.

It also calculates abstract word count
and author count.

### Verification

A successful execution displays:

    Pipeline executed successfully!

The pipeline records execution details in a project log.

The following artifacts are created:

- `data/raw/case_raw.html` - original HTML document.
- `data/processed/case_processed.csv` - extracted and transformed data.

These results demonstrate that the pipeline can
acquire, validate, extract, and persist
information from an HTML document.

Automated tests provide additional verification
of the pipeline's expected behavior.

### Interpretation

HTML documents are primarily designed
for presentation in web browsers.

Extracting structured information requires
understanding the document's elements,
attributes, and organization.

Changes in page structure can affect
validation and extraction results.

Explicit validation and transformation stages
help identify these problems
and make web mining workflows more reproducible.

The resulting structured text and metadata
provide inputs for subsequent NLP analysis.

## Perform Initial Technical Modification

Be specific.
Plan an experiment and use the sections below to communicate it.
This is a small change to see if we can change something
mostly safe and still keep the application running:

### Changed

Replace this with a description of what you changed.

### Why

Replace this with a description of why you chose that.

### Predicted

Replace this with a description of what you expected would happen.

### What Happened

Replace this with a description of what you observed after making the change.
Did it match your prediction?
Briefly explain.

## Custom Project

Complete the sections that fit this project.
Leave the others for later.

### Question

Replace this with what you wanted to learn from the text.

### Source

Replace this with where the text came from and who wrote it.

### Acquisition and Validation

Replace this with how you collected the text and checked its structure.

### Cleaning

Replace this with your cleaning decisions and what they removed.

### Exploration

Replace this with the tokens, patterns, or measures you examined.

### Findings

Replace this with what you found. Include a chart or word cloud.

### Limitations

Replace this with what the results cannot tell you.

## Documentation Index

- **Home** - this landing page
- [**Project Instructions**](project-instructions.md)
- [**Glossary**](glossary.md)

## Project Links

- [GitHub Repository](https://github.com/denisecase/nlp-05-web-documents)
- [Example Pipeline](https://github.com/denisecase/nlp-05-web-documents/blob/main/src/nlp/pipeline_web_html.py)
- [Example Configuration](https://github.com/denisecase/nlp-05-web-documents/blob/main/src/nlp/config.py)
- [Pipeline Stages](https://github.com/denisecase/nlp-05-web-documents/tree/main/src/nlp)

## Project Resources

- [Project Instructions](project-instructions.md)
- [EPIC Workflows](https://professional-analytics.github.io/epic/)
- [Professional Python Project Explainer](https://pup-pack.github.io/professional-python-project-explainer/)
