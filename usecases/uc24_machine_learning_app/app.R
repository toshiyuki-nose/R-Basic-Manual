library(shiny)
source("scripts/analysis.R", local = TRUE)

customers <- read_sample("data/sample.csv")
fit <- fit_model(customers)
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
  div(class="tagline","UC24 / MODEL EXPLORER"), h1("Purchase probability"),
  sidebarLayout(
    sidebarPanel(width=4,h3("Customer scenario"),
      sliderInput("visits","Visits in 30 days",0,15,5,step=1),
      sliderInput("cart","Items in cart",0,10,2,step=1),
      sliderInput("days","Days since last visit",0,30,7,step=1),
      sliderInput("threshold","Decision threshold",0.05,0.95,0.5,step=0.05),
      p("Synthetic data. No customer details are saved.")),
    mainPanel(width=8, uiOutput("cards"),
      div(class="panelbox",h3("What if the cart size changed?"),
          plotOutput("curve",height="245px"),
          p("The dot marks the current scenario. The dashed line is the threshold.")),
      div(class="panelbox",h3("Holdout results at this threshold"),tableOutput("metrics"),
          p("A higher estimated purchase probability does not imply a larger response to an offer.")))
  )
)

server <- function(input, output, session) {
  scenario <- reactive({
    req(input$visits, input$cart, input$days, input$threshold)
    score_case(fit,input$visits,input$cart,input$days,input$threshold)
  })
  evaluation <- reactive({ req(input$threshold); evaluate(fit,customers,input$threshold) })
  output$cards <- renderUI({
    s <- scenario()
    div(class="metrics",div(class="metric","30-day probability",strong(sprintf("%.1f%%",100*s$probability))),
        div(class="metric","Decision",strong(if(s$flagged) "Flag" else "Below cutoff")))
  })
  output$curve <- renderPlot({
    s <- scenario()
    grid <- data.frame(visits=s$visits,cart_items=0:10,days_since_visit=s$days_since_visit)
    par(mar=c(4,4,1,1),las=1)
    plot(0:10,100*predict(fit,grid,type="response"),type="l",col="#08756b",lwd=3,
         ylim=c(0,100),xlab="Items in cart",ylab="Probability (%)")
    abline(h=100*s$threshold,lty=2,col="#b55120")
    points(s$cart_items,100*s$probability,pch=19,cex=1.7,col="#183b55")
  })
  output$metrics <- renderTable(evaluation(), digits=3)
}
shinyApp(ui,server)
