#import "ViewStats.h"

@interface ViewStats ()

@end

@implementation ViewStats

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Debug: verificar que chartView no sea nil
    if (self.chartView == nil) {
        NSLog(@"❌ chartView is nil - check IBOutlet connection");
        return;
    }
    
    NSLog(@"✅ chartView is connected");
    
    [self setupChart];
    [self updateChartWithWeeklyData];
}

- (void)setupChart {
    // Configurar aspecto básico del gráfico
    self.chartView.chartDescription.enabled = NO;
    self.chartView.drawGridBackgroundEnabled = NO;
    self.chartView.drawBarShadowEnabled = NO;
    self.chartView.drawValueAboveBarEnabled = YES;
    
    // Configurar eje X
    ChartXAxis *xAxis = self.chartView.xAxis;
    xAxis.labelPosition = XAxisLabelPositionBottom;
    xAxis.drawGridLinesEnabled = NO;
    xAxis.granularity = 1.0;
    xAxis.labelCount = 7;
    
    // Configurar eje Y izquierdo
    ChartYAxis *leftAxis = self.chartView.leftAxis;
    leftAxis.drawGridLinesEnabled = YES;
    leftAxis.axisMinimum = 0.0;
    leftAxis.granularityEnabled = YES;
    leftAxis.granularity = 20.0;
    
    // Ocultar eje Y derecho
    self.chartView.rightAxis.enabled = NO;
    
    // Configurar leyenda
    self.chartView.legend.enabled = YES;
    
    // No data text
    self.chartView.noDataText = @"Cargando datos...";
    self.chartView.noDataFont = [NSFont systemFontOfSize:15];
}

- (void)updateChartWithWeeklyData {
    NSArray *days = @[@"Lun", @"Mar", @"Mié", @"Jue", @"Vie", @"Sáb", @"Dom"];
    NSArray *values = @[@124, @135, @118, @145, @132, @128, @140];
    
    NSLog(@"📊 Setting weekly data: %@", values);

    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < days.count; i++) {
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:[values[i] doubleValue]];
        [dataEntries addObject:entry];
    }
    
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@"Consumo Diario (Litros)"];
    
    // ⚠️ CORREGIDO: Usar NSColor directamente
    dataSet.colors = @[[NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0]]; // Verde #4CAF50
    dataSet.valueFont = [NSFont systemFontOfSize:12];
    dataSet.valueTextColor = [NSColor blackColor];
    dataSet.drawValuesEnabled = YES;
    
    BarChartData *data = [[BarChartData alloc] initWithDataSet:dataSet];
    
    self.chartView.data = data;
    
    // Establecer etiquetas del eje X
    self.chartView.xAxis.valueFormatter = [[ChartIndexAxisValueFormatter alloc] initWithValues:days];
    
    [self.chartView notifyDataSetChanged];
    
    NSLog(@"✅ Data set with %lu entries", (unsigned long)dataEntries.count);
}

- (void)updateChartWithMonthlyData {
    NSArray *months = @[@"Ene", @"Feb", @"Mar", @"Abr", @"May", @"Jun"];
    NSArray *values = @[@3850, @3920, @4010, @4150, @3980, @4100];
    
    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < months.count; i++) {
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:[values[i] doubleValue]];
        [dataEntries addObject:entry];
    }
    
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@"Consumo Mensual (Litros)"];
    
    // ⚠️ CORREGIDO: Usar NSColor directamente
    dataSet.colors = @[[NSColor colorWithRed:0.13 green:0.59 blue:0.95 alpha:1.0]]; // Azul #2196F3
    dataSet.valueFont = [NSFont systemFontOfSize:12];
    dataSet.valueTextColor = [NSColor blackColor];
    dataSet.drawValuesEnabled = YES;
    
    BarChartData *data = [[BarChartData alloc] initWithDataSet:dataSet];
    self.chartView.data = data;
    
    // Establecer etiquetas del eje X
    self.chartView.xAxis.valueFormatter = [[ChartIndexAxisValueFormatter alloc] initWithValues:months];
    
    // Animación
    [self.chartView animateWithYAxisDuration:1.0 easingOption:ChartEasingOptionEaseInOutQuart];
}

- (IBAction)semanalMensualSegment:(id)sender {
    NSSegmentedControl *segment = (NSSegmentedControl *)sender;
    
    if (segment.selectedSegment == 0) {
        [self updateChartWithWeeklyData];
    } else {
        [self updateChartWithMonthlyData];
    }
}

@end
