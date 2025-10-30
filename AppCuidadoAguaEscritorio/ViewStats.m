#import "ViewStats.h"
#import "DatabaseManager.h"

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
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    NSDictionary *consumoSemanal = [dbManager consumoAgrupadoPorDiaUltimaSemana];
    
    NSLog(@"📊 Datos semanales de la BD: %@", consumoSemanal);
    
    // Obtener los últimos 7 días
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSDateFormatter *dayFormatter = [[NSDateFormatter alloc] init];
    [dayFormatter setDateFormat:@"EEE"];
    [dayFormatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"es"]];
    
    NSMutableArray *days = [NSMutableArray array];
    NSMutableArray *values = [NSMutableArray array];
    
    // Generar array de los últimos 7 días
    for (int i = 6; i >= 0; i--) {
        NSDate *date = [[NSDate date] dateByAddingTimeInterval:-i * 24 * 60 * 60];
        NSString *dateKey = [dateFormatter stringFromDate:date];
        NSString *dayName = [[dayFormatter stringFromDate:date] capitalizedString];
        
        [days addObject:dayName];
        
        // Buscar consumo para esta fecha
        NSNumber *consumo = consumoSemanal[dateKey];
        if (consumo) {
            [values addObject:consumo];
        } else {
            [values addObject:@0]; // Si no hay datos, usar 0
        }
    }
    
    NSLog(@"📈 Días: %@", days);
    NSLog(@"📈 Valores: %@", values);
    
    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < days.count; i++) {
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:[values[i] doubleValue]];
        [dataEntries addObject:entry];
    }
    
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@"Consumo Diario (Litros)"];
    
    dataSet.colors = @[[NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0]]; // Verde #4CAF50
    dataSet.valueFont = [NSFont systemFontOfSize:12];
    dataSet.valueTextColor = [NSColor blackColor];
    dataSet.drawValuesEnabled = YES;
    
    BarChartData *data = [[BarChartData alloc] initWithDataSet:dataSet];
    
    self.chartView.data = data;
    
    // Establecer etiquetas del eje X
    self.chartView.xAxis.valueFormatter = [[ChartIndexAxisValueFormatter alloc] initWithValues:days];
    
    [self.chartView notifyDataSetChanged];
    
    NSLog(@"✅ Gráfico semanal actualizado con %lu entradas", (unsigned long)dataEntries.count);
}

- (void)updateChartWithMonthlyData {
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    NSDictionary *consumoMensual = [dbManager consumoAgrupadoPorSemanaUltimoMes];
    
    NSLog(@"📊 Datos mensuales de la BD: %@", consumoMensual);
    
    // Ordenar las semanas
    NSArray *sortedWeeks = [[consumoMensual allKeys] sortedArrayUsingSelector:@selector(compare:)];
    NSMutableArray *months = [NSMutableArray array];
    NSMutableArray *values = [NSMutableArray array];
    
    // Tomar las últimas 6 semanas o menos si no hay suficientes
    NSInteger startIndex = MAX(0, (NSInteger)sortedWeeks.count - 6);
    for (NSInteger i = startIndex; i < sortedWeeks.count; i++) {
        NSString *week = sortedWeeks[i];
        [months addObject:week];
        [values addObject:consumoMensual[week]];
    }
    
    // Si no hay datos, mostrar array vacío
    if (months.count == 0) {
        months = [@[@"Sem 1", @"Sem 2", @"Sem 3", @"Sem 4"] mutableCopy];
        values = [@[@0, @0, @0, @0] mutableCopy];
    }
    
    NSLog(@"📈 Semanas: %@", months);
    NSLog(@"📈 Valores: %@", values);
    
    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < months.count; i++) {
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:[values[i] doubleValue]];
        [dataEntries addObject:entry];
    }
    
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@"Consumo Semanal (Litros)"];
    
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
    
    NSLog(@"✅ Gráfico mensual actualizado con %lu entradas", (unsigned long)dataEntries.count);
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
