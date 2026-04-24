# Autism Insurance Mandates and Behavioral Treatment Dashboard

library(shiny)
library(plotly)
library(dplyr)
library(readr)
library(DT)
library(htmltools)
library(scales)

policy_data <- read_csv("data/state_generosity_scores_2016_2023_fips_v2.csv", show_col_types = FALSE)
summary_data <- read_csv("data/behavioral_treatment_state_year_summary.csv", show_col_types = FALSE)

state_lookup <- c(setNames(state.abb, state.name), "District of Columbia" = "DC")
policy_data$state_abbr <- state_lookup[policy_data$state]

summary_data <- summary_data %>%
  mutate(age_group = factor(age_group, levels = c("0-9", "10-17")))

plot_data <- summary_data %>%
  left_join(
    policy_data %>% select(state, year, score, state_abbr),
    by = c("state", "year")
  )

label_data <- data.frame(
  state = c(state.name, "District of Columbia"),
  state_abbr = c(state.abb, "DC"),
  lon = c(state.center$x, -77.01),
  lat = c(state.center$y, 38.91)
)

map_behavior <- summary_data %>%
  group_by(state, year) %>%
  summarise(
    behavioral_treatment_pct = weighted.mean(
      behavioral_treatment_pct,
      w = sample_n,
      na.rm = TRUE
    ),
    sample_n = sum(sample_n, na.rm = TRUE),
    .groups = "drop"
  )

map_data <- policy_data %>%
  left_join(map_behavior, by = c("state", "year")) %>%
  left_join(label_data, by = c("state", "state_abbr"))

age_colors <- c("0-9" = "#D97A5A", "10-17" = "#5A9B6F")

policy_colorscale <- list(
  list(0.00, "#F6F1C8"),
  list(0.25, "#ECE39F"),
  list(0.50, "#C7DDF1"),
  list(0.75, "#6FA9D9"),
  list(1.00, "#1B6BBE")
)

behavior_colorscale <- list(
  list(0.00, "#F7FBFF"),
  list(0.25, "#D6EAF8"),
  list(0.50, "#93C5FD"),
  list(0.75, "#3B82F6"),
  list(1.00, "#1E3A8A")
)

ui <- navbarPage(
  title = "ASD Mandates Dashboard",
  collapsible = TRUE,

  header = tags$head(
    tags$style(HTML("
      body {
        font-family: 'Segoe UI', Arial, sans-serif;
        background: #F4F7FB;
        color: #17324D;
      }

      .navbar-default {
        background: linear-gradient(90deg, #0E3A66, #2E6FBE);
        border: none;
      }

      .navbar-default .navbar-brand,
      .navbar-default .navbar-nav > li > a {
        color: white !important;
        font-weight: 600;
      }

      .navbar-default .navbar-nav > .active > a,
      .navbar-default .navbar-nav > .active > a:hover,
      .navbar-default .navbar-nav > .active > a:focus {
        background-color: rgba(255,255,255,0.14) !important;
        color: white !important;
      }

      h2 {
        color: #123A63;
        font-weight: 700;
        margin-bottom: 6px;
      }

      h3 {
        color: #123A63;
        font-weight: 700;
        margin-top: 0px;
      }

      .well {
        background: white;
        border: 1px solid #E3EBF5;
        border-radius: 14px;
        box-shadow: 0 3px 12px rgba(0, 0, 0, 0.05);
      }

      .repo-box {
        background-color: #FFFFFF;
        border: 1px solid #DCE6F2;
        padding: 12px 14px;
        border-radius: 10px;
        margin-top: 12px;
        margin-bottom: 16px;
        box-shadow: 0 2px 10px rgba(0, 0, 0, 0.04);
      }

      .chart-card {
        background: white;
        border: 1px solid #E3EBF5;
        border-radius: 16px;
        box-shadow: 0 4px 16px rgba(17, 35, 63, 0.06);
        padding: 18px 20px;
        margin-bottom: 22px;
      }

      .section-note {
        background-color: #F8FAFD;
        border-left: 4px solid #2E6FBE;
        padding: 12px 14px;
        margin-top: 12px;
        margin-bottom: 18px;
        border-radius: 8px;
        line-height: 1.6;
      }

      .impact-note {
        background: linear-gradient(180deg, #F4F8FF, #EDF4FF);
        border: 1px solid #D8E4F7;
        padding: 16px 18px;
        margin-top: 24px;
        border-radius: 12px;
      }
    "))
  ),

  tabPanel(
    title = "Dashboard",
    fluidPage(
      br(),
      h2("Autism Insurance Mandate Generosity and Behavioral Treatment"),
      p("Interactive dashboard for Joseph Lee's MSPH thesis topic."),

      div(
        class = "repo-box",
        strong("GitHub repository: "),
        tags$a(
          href = "https://github.com/jiueseppe/DATA-555-Final-Project",
          target = "_blank",
          "jiueseppe/DATA-555-Final-Project"
        )
      ),

      sidebarLayout(
        sidebarPanel(
          width = 3,

          h4("Map controls"),
          sliderInput("map_year", "Select year for the map:", 2016, 2023, 2023, step = 1, sep = ""),

          radioButtons(
            "map_metric",
            "Color map by:",
            choices = c(
              "Mandate generosity" = "policy",
              "Behavioral treatment (%)" = "behavior"
            ),
            selected = "policy"
          ),

          checkboxInput("show_state_labels", "Show state abbreviations on map", TRUE),

          tags$hr(),

          h4("Scatterplot controls"),
          sliderInput("year_range", "Select years for the utilization plot:", 2016, 2023, c(2016, 2023), step = 1, sep = ""),

          checkboxGroupInput(
            "age_groups",
            "Show age groups:",
            choices = c("0-9", "10-17"),
            selected = c("0-9", "10-17")
          ),

          helpText("Tip: You can click legend items inside the scatterplot to hide or show a group.")
        ),

        mainPanel(
          width = 9,

          div(
            class = "chart-card",
            h3("Autism Mandates and Behavioral Treatment Map"),
            plotlyOutput("policy_map", height = "560px"),
            uiOutput("policy_takeaway")
          ),

          div(
            class = "chart-card",
            h3("Behavioral Treatment by Mandate Generosity"),
            plotlyOutput("util_scatter", height = "540px"),
            uiOutput("scatter_takeaway")
          ),

          div(
            class = "chart-card",
            h3("State-Year Data Table"),
            DTOutput("state_table")
          ),

          div(
            class = "impact-note",
            strong("Why this dashboard matters. "),
            "Autism-related behavioral treatment can be intensive and expensive, so policy design may shape whether privately insured children can realistically access care. ",
            "This dashboard helps families, policymakers, and researchers quickly compare mandate generosity with behavioral treatment use across states and years."
          )
        )
      )
    )
  ),

  tabPanel(
    title = "Data & Methods",
    fluidPage(
      br(),
      h2("Dataset description"),
      p(
        "This dashboard combines two data sources from 2016 to 2023. ",
        "The map uses a state-by-year autism insurance mandate generosity panel. ",
        "The behavioral treatment figures use a state-year-age-group summary built from the National Survey of Children’s Health (NSCH), an annual parent/caregiver survey conducted by the U.S. Census Bureau. ",
        "The study population is privately insured children ages 0 to 17 with parent-reported autism spectrum disorder. ",
        "The child-level analytic dataset is confidential, so the dashboard uses only an aggregated summary file."
      ),
      p(
        HTML(
          'Public NSCH source: <a href="https://www.childhealthdata.org/learn-about-the-nsch/NSCH" target="_blank">Child and Adolescent Health Measurement Initiative</a>.'
        )
      ),
      br(),
      h3("Files used by the app"),
      tags$ul(
        tags$li(tags$code("data/state_generosity_scores_2016_2023_fips_v2.csv"), " = state-year mandate generosity file"),
        tags$li(tags$code("data/behavioral_treatment_state_year_summary.csv"), " = confidential state-year-age-group behavioral treatment summary")
      )
    )
  )
)

server <- function(input, output, session) {

  output$policy_map <- renderPlotly({

    map_now <- map_data %>%
      filter(year == input$map_year)

    if (input$map_metric == "policy") {

      p <- plot_ly(
        data = map_now,
        type = "choropleth",
        locationmode = "USA-states",
        locations = ~state_abbr,
        z = ~score,
        zmin = 0,
        zmax = 4,
        colorscale = policy_colorscale,
        text = ~paste0(
          "<b>", state, "</b>",
          "<br>Year: ", year,
          "<br>Mandate generosity score: ", round(score, 1),
          "<br>Behavioral treatment: ", round(behavioral_treatment_pct, 1), "%",
          "<br>Sample size: ", comma(sample_n)
        ),
        hovertemplate = "%{text}<extra></extra>",
        marker = list(line = list(color = "white", width = 0.7)),
        colorbar = list(title = "Score")
      )

      map_title <- paste0("Mandate Generosity Score (", input$map_year, ")")

    } else {

      p <- plot_ly(
        data = map_now,
        type = "choropleth",
        locationmode = "USA-states",
        locations = ~state_abbr,
        z = ~behavioral_treatment_pct,
        zmin = 0,
        zmax = 100,
        colorscale = behavior_colorscale,
        text = ~paste0(
          "<b>", state, "</b>",
          "<br>Year: ", year,
          "<br>Behavioral treatment: ", round(behavioral_treatment_pct, 1), "%",
          "<br>Mandate generosity score: ", round(score, 1),
          "<br>Sample size: ", comma(sample_n)
        ),
        hovertemplate = "%{text}<extra></extra>",
        marker = list(line = list(color = "white", width = 0.7)),
        colorbar = list(title = "%")
      )

      map_title <- paste0("Behavioral Treatment Utilization (", input$map_year, ")")
    }

    if (input$show_state_labels) {
      p <- p %>%
        add_trace(
          data = map_now,
          type = "scattergeo",
          mode = "text",
          lon = ~lon,
          lat = ~lat,
          text = ~state_abbr,
          hoverinfo = "skip",
          showlegend = FALSE,
          textfont = list(size = 10, color = "rgba(25,35,55,0.75)")
        )
    }

    p %>%
      layout(
        title = list(text = map_title),
        geo = list(
          scope = "usa",
          projection = list(type = "albers usa"),
          showlakes = FALSE,
          bgcolor = "rgba(0,0,0,0)"
        ),
        margin = list(l = 10, r = 10, t = 60, b = 0)
      )
  })

  output$policy_takeaway <- renderUI({

    map_now <- map_data %>%
      filter(year == input$map_year)

    if (input$map_metric == "policy") {

      avg_score <- round(mean(map_now$score, na.rm = TRUE), 2)
      zero_states <- sum(map_now$score == 0, na.rm = TRUE)
      high_states <- sum(map_now$score >= 3, na.rm = TRUE)

      div(
        class = "section-note",
        HTML(
          paste0(
            "<strong>Key takeaway.</strong> In ", input$map_year,
            ", mandate generosity ranged from ",
            min(map_now$score, na.rm = TRUE),
            " to ",
            max(map_now$score, na.rm = TRUE),
            ", with an average score of ",
            avg_score,
            ". ",
            zero_states,
            " states had a score of 0, while ",
            high_states,
            " states were at 3.0 or higher."
          )
        )
      )

    } else {

      avg_pct <- round(mean(map_now$behavioral_treatment_pct, na.rm = TRUE), 1)
      min_pct <- round(min(map_now$behavioral_treatment_pct, na.rm = TRUE), 1)
      max_pct <- round(max(map_now$behavioral_treatment_pct, na.rm = TRUE), 1)

      div(
        class = "section-note",
        HTML(
          paste0(
            "<strong>Key takeaway.</strong> In ", input$map_year,
            ", behavioral treatment utilization ranged from ",
            min_pct, "% to ", max_pct, "%, with a mean of ", avg_pct,
            "%. The map makes it easy to compare whether states with more generous policy environments also tend to show higher treatment use."
          )
        )
      )
    }
  })

  scatter_data <- reactive({
    plot_data %>%
      filter(
        year >= input$year_range[1],
        year <= input$year_range[2],
        age_group %in% input$age_groups
      ) %>%
      filter(!is.na(score), !is.na(behavioral_treatment_pct))
  })

  output$util_scatter <- renderPlotly({

    dat <- scatter_data()

    set.seed(123)
    dat$score_jitter <- jitter(dat$score, amount = 0.08)

    p <- plot_ly()
    groups <- unique(as.character(dat$age_group))

    for (g in groups) {

      one_group <- dat %>% filter(age_group == g)

      p <- p %>%
        add_markers(
          data = one_group,
          x = ~score_jitter,
          y = ~behavioral_treatment_pct,
          color = I(age_colors[g]),
          name = g,
          marker = list(
            size = 10,
            opacity = 0.78,
            line = list(color = "white", width = 0.8)
          ),
          text = ~paste0(
            "<b>", state, "</b>",
            "<br>Year: ", year,
            "<br>Age group: ", age_group,
            "<br>Mandate score: ", round(score, 1),
            "<br>Behavioral treatment: ", round(behavioral_treatment_pct, 1), "%",
            "<br>Sample size: ", sample_n
          ),
          hovertemplate = "%{text}<extra></extra>"
        )

      if (nrow(one_group) >= 2) {
        fit <- lm(behavioral_treatment_pct ~ score, data = one_group)
        x_line <- seq(min(one_group$score), max(one_group$score), length.out = 100)
        y_line <- predict(fit, newdata = data.frame(score = x_line))

        p <- p %>%
          add_lines(
            x = x_line,
            y = y_line,
            name = paste0(g, " trend"),
            line = list(color = age_colors[g], dash = "dash", width = 3),
            hoverinfo = "text",
            text = paste0(g, " trend")
          )
      }
    }

    p %>%
      layout(
        title = list(text = "Behavioral Treatment Utilization by Mandate Generosity"),
        xaxis = list(
          title = "Mandate Generosity Score (0 to 4)",
          tickmode = "array",
          tickvals = c(0, 0.5, 1, 1.5, 2, 3, 4),
          ticktext = c("0", "0.5", "1", "1.5", "2", "3", "4")
        ),
        yaxis = list(
          title = "Behavioral Treatment Utilization (%)",
          range = c(0, 80)
        ),
        legend = list(orientation = "h", x = 0, y = 1.1),
        margin = list(l = 80, r = 20, t = 80, b = 70)
      )
  })

  output$scatter_takeaway <- renderUI({

    dat <- scatter_data()

    if (nrow(dat) == 0) {
      return(div(class = "section-note", "No data available for the selected filters."))
    }

    avg_0_9 <- dat %>%
      filter(age_group == "0-9") %>%
      summarise(x = round(mean(behavioral_treatment_pct, na.rm = TRUE), 1)) %>%
      pull(x)

    avg_10_17 <- dat %>%
      filter(age_group == "10-17") %>%
      summarise(x = round(mean(behavioral_treatment_pct, na.rm = TRUE), 1)) %>%
      pull(x)

    if (length(avg_0_9) == 0) avg_0_9 <- NA
    if (length(avg_10_17) == 0) avg_10_17 <- NA

    div(
      class = "section-note",
      HTML(
        paste0(
          "<strong>Key takeaway.</strong> Across the selected years, the average behavioral treatment rate was ",
          ifelse(is.na(avg_0_9), "not available", paste0(avg_0_9, "%")),
          " for ages 0 to 9 and ",
          ifelse(is.na(avg_10_17), "not available", paste0(avg_10_17, "%")),
          " for ages 10 to 17. Points farther to the right often sit higher on the chart, which suggests that higher mandate generosity tends to align with higher behavioral treatment utilization, especially among younger children."
        )
      )
    )
  })

  output$state_table <- renderDT({

    table_data <- scatter_data() %>%
      transmute(
        State = state,
        Year = year,
        `Age group` = age_group,
        `Mandate score` = round(score, 1),
        `Behavioral treatment (%)` = round(behavioral_treatment_pct, 1),
        `Sample size` = sample_n
      )

    datatable(
      table_data,
      rownames = FALSE,
      filter = "top",
      options = list(pageLength = 10, scrollX = TRUE),
      class = "compact stripe hover"
    )
  })
}

shinyApp(ui = ui, server = server)
