//
//  ViewRecomendaciones.m
//  AppCuidadoAguaEscritorio
//
//  Created by Alejandro Francisco Ruiz Guerrero on 01/11/25.
//

#import "ViewRecomendaciones.h"
#import "DatabaseManager.h"

@interface ViewRecomendaciones ()

@end

@implementation ViewRecomendaciones

- (void)viewDidLoad {
    [super viewDidLoad];
    [self generarRecomendacionPersonalizada];
}

- (void)generarRecomendacionPersonalizada {
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    
    double consumoHoy = [dbManager totalConsumidoHoy];
    double consumoUltimaSemana = [dbManager totalConsumidoUltimaSemana];
    double promedioDiario = consumoUltimaSemana / 7.0;
    
    NSMutableString *recomendacion = [NSMutableString stringWithString:@"💧 Recomendaciones para ti:\n\n"];
    
    if (consumoHoy > 10) {
        [recomendacion appendString:@"• Tu consumo hoy es alto. Considera reducir el tiempo de duchas.\n"];
    } else if (consumoHoy < 5) {
        [recomendacion appendString:@"• ¡Buen trabajo! Tu consumo hoy es bajo. Mantén este ritmo.\n"];
    }
    
    if (promedioDiario > 12) {
        [recomendacion appendString:@"• Tu promedio semanal es elevado. Cierra llaves mientras te enjabonas.\n"];
    } else if (promedioDiario < 8) {
        [recomendacion appendString:@"• Excelente gestión del agua esta semana. ¡Felicidades!\n"];
    }
    
    [recomendacion appendString:@"• Revisa que no haya fugas en grifos y tuberías.\n"];
    [recomendacion appendString:@"• Usa la lavadora con carga completa para optimizar agua.\n"];
    [recomendacion appendString:@"• Riega plantas por la mañana o noche para reducir evaporación.\n"];
    
    [recomendacion appendFormat:@"\n📊 Estadísticas:\n"];
    [recomendacion appendFormat:@"Consumo hoy: %.1f L\n", consumoHoy];
    [recomendacion appendFormat:@"Promedio semanal: %.1f L/día", promedioDiario];
    
    self.textRecomendaciones.stringValue = recomendacion;
}

@end
