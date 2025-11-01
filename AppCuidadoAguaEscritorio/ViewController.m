//
//  ViewController.m
//  AppCuidadoAguaEscritorio
//
//  Created by Alejandro Francisco Ruiz Guerrero on 29/10/25.
//

#import "ViewController.h"
#import "DatabaseManager.h"

@interface ViewController ()
@property (nonatomic, assign) double threshold; // Umbral para el status
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    [dbManager createDatabaseIfNeeded];
    
    // Configurar el date picker
    self.datePicker.maxDate = [NSDate date];
    
    // Configurar el threshold (puedes ajustar este valor)
    self.threshold = 10.0;
    
    // Configurar stepper
    self.stepper.minValue = 0.0;
    self.stepper.increment = 0.5;
    
    // Inicializar el input label
    self.inputLabels.stringValue = @"0.0";
    self.stepper.doubleValue = 0.0;
    
    // Actualizar la interfaz
    [self updateGastoActualLabel];
    [self updateStatus];
}

- (void)setRepresentedObject:(id)representedObject {
    [super setRepresentedObject:representedObject];
}

#pragma mark - Actions

- (IBAction)stepperValueChanged:(id)sender {
    // Obtener el valor del stepper
    double stepperValue = self.stepper.doubleValue;
    
    // Asegurarse de que el valor sea mayor que cero
    if (stepperValue <= 0) {
        stepperValue = 0.0;
        self.stepper.doubleValue = stepperValue;
    }
    
    // Actualizar el label con el valor formateado
    self.inputLabels.stringValue = [NSString stringWithFormat:@"%.1f", stepperValue];
}

- (IBAction)añadir:(id)sender {
    // Obtener la cantidad del input label
    double cantidad = [self.inputLabels.stringValue doubleValue];
    
    // Validar que la cantidad sea mayor a cero
    if (cantidad <= 0) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Error"];
        [alert setInformativeText:@"La cantidad debe ser mayor a cero."];
        [alert addButtonWithTitle:@"OK"];
        [alert runModal];
        return;
    }
    
    // Obtener la fecha del date picker
    NSDate *selectedDate = self.datePicker.dateValue;
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *fechaString = [dateFormatter stringFromDate:selectedDate];
    
    // Insertar en la base de datos
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    BOOL success = [dbManager insertRegistroWithCantidad:cantidad fecha:fechaString];
    
    if (success) {
        NSLog(@"Registro añadido: %.1f litros en %@", cantidad, fechaString);
        
        // Resetear el stepper y input label
        self.stepper.doubleValue = 0.0;
        self.inputLabels.stringValue = @"0.0";
        
        // Actualizar la interfaz
        [self updateGastoActualLabel];
        [self updateStatus];
        
        // Mostrar confirmación
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Éxito"];
        [alert setInformativeText:[NSString stringWithFormat:@"Se añadieron %.1f litros correctamente.", cantidad]];
        [alert addButtonWithTitle:@"OK"];
        [alert runModal];
    } else {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Error"];
        [alert setInformativeText:@"No se pudo guardar el registro en la base de datos."];
        [alert addButtonWithTitle:@"OK"];
        [alert runModal];
    }
}

#pragma mark - Helper Methods

- (void)updateGastoActualLabel {
    // Obtener la fecha de hoy
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *hoyString = [dateFormatter stringFromDate:[NSDate date]];
    
    // Calcular el total consumido hoy
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    double totalHoy = [dbManager totalConsumidoBetweenFechaInicio:hoyString fechaFin:hoyString];
    
    // Actualizar el label
    self.gastoActualLabel.stringValue = [NSString stringWithFormat:@"%.1f litros", totalHoy];
}

- (void)updateStatus {
    // Obtener la fecha de hoy
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *hoyString = [dateFormatter stringFromDate:[NSDate date]];
    
    // Calcular el total consumido hoy
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    double totalHoy = [dbManager totalConsumidoBetweenFechaInicio:hoyString fechaFin:hoyString];
    
    // Determinar el status según el threshold
    NSString *statusText;
    NSString *imageName;
    
    if (totalHoy >= self.threshold) {
        statusText = @"Status Excedido";
        imageName = @"NSStatusUnavailable";
    } else if (totalHoy < self.threshold && totalHoy >= (self.threshold - 2)) {
        statusText = @"Status en Límite";
        imageName = @"NSStatusPartiallyAvailable";
    } else {
        statusText = @"Status Saludable";
        imageName = @"NSStatusAvailable";
    }
    
    // Actualizar la interfaz
    self.statusLabel.stringValue = statusText;
    self.statusImage.image = [NSImage imageNamed:imageName];
}

#pragma mark - Date Picker Change (Opcional)

// Si quieres que al cambiar la fecha se actualice el gasto actual
- (IBAction)datePickerChanged:(id)sender {
    [self updateGastoActualLabel];
    [self updateStatus];
}

@end
