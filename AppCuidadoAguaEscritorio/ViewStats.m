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
    self.periodSegment.selectedSegment = 0;
    [self setupChart];
    [self updateChartWithWeeklyData];
}

- (void)setupChart {
    // Configurar aspecto básico del gráfico
    self.chartView.chartDescription.enabled = NO;
    self.chartView.drawGridBackgroundEnabled = NO;
    self.chartView.drawBarShadowEnabled = NO;
    self.chartView.drawValueAboveBarEnabled = YES;
    self.chartView.dragEnabled = YES;
    self.chartView.pinchZoomEnabled = YES;
    self.chartView.doubleTapToZoomEnabled = YES;
    
    // Configurar eje X - SIN ETIQUETAS
    ChartXAxis *xAxis = self.chartView.xAxis;
    xAxis.enabled = YES;
    xAxis.drawLabelsEnabled = NO; // ❌ NO mostrar etiquetas
    xAxis.drawGridLinesEnabled = NO;
    xAxis.drawAxisLineEnabled = NO;
    xAxis.granularity = 1.0;
    
    // Configurar eje Y izquierdo
    ChartYAxis *leftAxis = self.chartView.leftAxis;
    leftAxis.drawGridLinesEnabled = YES;
    leftAxis.gridColor = [NSColor colorWithWhite:0.9 alpha:1.0];
    leftAxis.axisMinimum = 0.0;
    leftAxis.granularity = 5.0;
    leftAxis.drawAxisLineEnabled = YES;
    leftAxis.labelTextColor = [NSColor darkGrayColor];
    
    // Ocultar eje Y derecho
    self.chartView.rightAxis.enabled = YES;
    self.chartView.legend.enabled = YES;
    
    // No data text
    self.chartView.noDataText = @"No hay datos disponibles";
    self.chartView.noDataFont = [NSFont systemFontOfSize:15];
    self.chartView.noDataTextColor = [NSColor grayColor];
}

- (void)updateChartWithWeeklyData {
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    NSDictionary *consumoSemanal = [dbManager consumoAgrupadoPorDiaUltimaSemana];
    
    NSLog(@"📊 Datos semanales de la BD: %@", consumoSemanal);
    
    // Obtener los últimos 7 días
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSMutableArray *values = [NSMutableArray array];
    
    // Generar array de los últimos 7 días
    for (int i = 6; i >= 0; i--) {
        NSDate *date = [[NSDate date] dateByAddingTimeInterval:-i * 24 * 60 * 60];
        NSString *dateKey = [dateFormatter stringFromDate:date];
        
        // Buscar consumo para esta fecha
        NSNumber *consumo = consumoSemanal[dateKey];
        if (consumo) {
            [values addObject:consumo];
        } else {
            [values addObject:@0]; // Si no hay datos, usar 0
        }
    }
    
    NSLog(@"📈 Valores semanales: %@", values);
    
    // Crear entradas para BarChart
    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < values.count; i++) {
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:[values[i] doubleValue]];
        [dataEntries addObject:entry];
    }
    
    // Crear dataset de BARRAS
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@""];
    
    // Configurar colores de las barras
    dataSet.colors = @[
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0], // Verde
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0],
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0],
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0],
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0],
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0],
        [NSColor colorWithRed:0.30 green:0.69 blue:0.31 alpha:1.0]
    ];
    
    dataSet.valueFont = [NSFont systemFontOfSize:11];
    dataSet.valueTextColor = [NSColor blackColor];
    dataSet.drawValuesEnabled = YES; // Mostrar valores encima de las barras
    
    // Crear datos del gráfico de BARRAS
    BarChartData *data = [[BarChartData alloc] initWithDataSet:dataSet];
    
    // Configurar el ancho de las barras
    data.barWidth = 0.6;
    
    self.chartView.data = data;
    
    // Forzar actualización
    [self.chartView notifyDataSetChanged];
    [self.chartView setNeedsDisplay:YES];
    
    // Animación
    [self.chartView animateWithYAxisDuration:1.0 easingOption:ChartEasingOptionEaseInOutQuart];
    
    NSLog(@"✅ Gráfico semanal (barras) actualizado con %lu entradas", (unsigned long)dataEntries.count);
}

- (void)updateChartWithMonthlyData {
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    NSDictionary *consumoDiario = [dbManager consumoAgrupadoPorDiaUltimos30Dias];
    
    NSLog(@"📊 Datos diarios de los últimos 30 días: %@", consumoDiario);
    
    // Crear arrays ordenados cronológicamente
    NSMutableArray *allDates = [NSMutableArray array];
    NSMutableArray *allValues = [NSMutableArray array];
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"MM/dd"];
    
    // Calcular el rango de fechas
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *hoy = [NSDate date];
    NSDate *hace30Dias = [hoy dateByAddingTimeInterval:-30 * 24 * 60 * 60];
    
    NSDate *currentDate = hace30Dias;
    
    // Llenar arrays con todas las fechas en orden cronológico
    while ([currentDate compare:hoy] <= 0) {
        NSString *dateString = [formatter stringFromDate:currentDate];
        [allDates addObject:dateString];
        
        // Obtener el valor para esta fecha (0 si no existe)
        NSNumber *valor = consumoDiario[dateString] ?: @0.0;
        [allValues addObject:valor];
        
        currentDate = [calendar dateByAddingUnit:NSCalendarUnitDay value:1 toDate:currentDate options:0];
    }
    
    NSLog(@"📈 Total de días: %lu", (unsigned long)allDates.count);
    NSLog(@"📈 Último valor: %@ en %@", allValues.lastObject, allDates.lastObject);
    
    // Crear entradas para BarChart
    NSMutableArray *dataEntries = [NSMutableArray array];
    for (int i = 0; i < allDates.count; i++) {
        double valor = [allValues[i] doubleValue];
        BarChartDataEntry *entry = [[BarChartDataEntry alloc] initWithX:i y:valor];
        [dataEntries addObject:entry];
    }
    
    // VERIFICAR: ¿Tenemos datos?
    if (dataEntries.count == 0) {
        NSLog(@"❌ No hay entradas de datos para el gráfico");
        return;
    }
    
    NSLog(@"✅ Creando gráfico de BARRAS con %lu entradas", (unsigned long)dataEntries.count);
    
    // Crear dataset de BARRAS
    BarChartDataSet *dataSet = [[BarChartDataSet alloc] initWithEntries:dataEntries label:@""];
    
    // Configurar colores - azul para datos mensuales
    dataSet.colors = @[[NSColor colorWithRed:0.07 green:0.45 blue:0.87 alpha:1.0]]; // Azul
    
    dataSet.valueFont = [NSFont systemFontOfSize:9]; // Fuente más pequeña para muchos datos
    dataSet.valueTextColor = [NSColor blackColor];
    dataSet.drawValuesEnabled = NO; // Ocultar valores para no saturar (muchas barras)
    
    // Crear datos del gráfico de BARRAS
    BarChartData *data = [[BarChartData alloc] initWithDataSet:dataSet];
    
    // Configurar el ancho de las barras para muchos datos
    data.barWidth = 0.4;
    
    self.chartView.data = data;
    
    // Configurar eje X - SIN ETIQUETAS
    self.chartView.xAxis.drawLabelsEnabled = NO;
    self.chartView.xAxis.drawGridLinesEnabled = NO;
    self.chartView.xAxis.drawAxisLineEnabled = NO;
    
    // Configurar eje Y
    self.chartView.leftAxis.axisMinimum = 0.0;
    self.chartView.leftAxis.granularity = 5.0;
    
    // Forzar actualización
    [self.chartView notifyDataSetChanged];
    [self.chartView setNeedsDisplay:YES];
    
    // Animación
    [self.chartView animateWithYAxisDuration:1.2 easingOption:ChartEasingOptionEaseInOutCubic];
    
    NSLog(@"✅ Gráfico mensual (barras) configurado con %lu días", (unsigned long)dataEntries.count);
}

- (IBAction)semanalMensualSegment:(id)sender {
    NSSegmentedControl *segment = (NSSegmentedControl *)sender;
    
    if (segment.selectedSegment == 0) {
        NSLog(@"📊 Cambiando a vista semanal");
        [self updateChartWithWeeklyData];
    } else {
        NSLog(@"📊 Cambiando a vista mensual");
        [self updateChartWithMonthlyData];
    }
}

@end
