library(shiny)
source("scripts/analysis.R", local = TRUE)

orders <- read_sample("data/sample.csv")
ui <- fluidPage(
  tags$head(tags$style(HTML("
  body {background:#f2f6f7;color:#19384d;font-family:Arial,sans-serif}
  .container-fluid {max-width:1160px;margin:auto;padding:26px}
  h1 {font-size:30px;letter-spacing:-1px;font-weight:700;margin:8px 0 22px}
  h3 {font-size:19px;font-weight:600}
  .well,.panelbox {background:white;border:1px solid #dce6e9;border-radius:12px;
                    padding:20px;box-shadow:0 4px 16px #16395008;margin-bottom:18px}
  .metrics {display:flex;flex-wrap:wrap;gap:10px;margin-bottom:16px}
  .metric {flex:1;min-width:140px;background:#183b55;color:white;border-radius:10px;
           padding:16px;font-size:14px}
  .metric:first-child,.btn {background:#08756b;color:white}
  .metric strong {display:block;font-size:24px;margin-top:4px}
  .tagline {font-weight:bold;color:#08756b;letter-spacing:2px}
  .btn:hover {background:#045450;color:white}
  table {font-variant-numeric:tabular-nums}
"))),
  div(class="tagline","UC21 / RETAIL ANALYTICS"),
  h1("Sales explorer"),
  sidebarLayout(
    sidebarPanel(width=3, h3("Filter orders"),
      selectInput("region","Region",c("All",sort(unique(orders$region)))),
      selectInput("category","Category",c("All",sort(unique(orders$category)))),
      actionButton("reset","Reset filters"), hr(),
      downloadButton("download","Download orders"),
      p("Synthetic data · JPY")),
    mainPanel(width=9, uiOutput("cards"),
      div(class="panelbox",h3("Monthly revenue"),plotOutput("trend",height="270px")),
      div(class="panelbox",h3("Matching orders"),tableOutput("details")))
  )
)

server <- function(input, output, session) {
  selected <- reactive({
    req(input$region, input$category)
    validate(need(any((input$region == "All" | orders$region == input$region) &
                      (input$category == "All" | orders$category == input$category)),
                  "No orders match these filters."))
    sales_view(orders, input$region, input$category)
  })
  observeEvent(input$reset, {
    updateSelectInput(session,"region",selected="All")
    updateSelectInput(session,"category",selected="All")
  })
  output$cards <- renderUI({
    s <- selected()$summary
    money <- function(x) formatC(x, digits=0, format="f", big.mark=",")
    div(class="metrics",div(class="metric","Sales (JPY)",strong(money(s$sales_jpy))),
        div(class="metric","Orders",strong(s$orders)),
        div(class="metric","Average order (JPY)",strong(money(s$aov_jpy))))
  })
  output$trend <- renderPlot({
    d <- selected()$monthly
    par(mar=c(3,6,1,1),las=1)
    barplot(d$sales_jpy,names.arg=d$month,col="#08756b",border=NA)
  })
  output$details <- renderTable(selected()$orders, digits=0, striped=TRUE)
  output$download <- downloadHandler(filename="orders.csv",
    content=function(file) write.csv(selected()$orders,file,row.names=FALSE))
}
shinyApp(ui,server)
