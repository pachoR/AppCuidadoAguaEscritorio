#import "DatabaseManager.h"
#import <sqlite3.h>

@implementation DatabaseManager {
    sqlite3 *_database;
    NSString *_databasePath;
}

+ (instancetype)sharedInstance {
    static DatabaseManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupDatabasePath];
    }
    return self;
}

- (void)setupDatabasePath {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES);
    NSString *applicationSupportDirectory = [paths firstObject];
    NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleName"];
    NSString *appSupportSubdirectory = [applicationSupportDirectory stringByAppendingPathComponent:appName];
    
    [[NSFileManager defaultManager] createDirectoryAtPath:appSupportSubdirectory
                              withIntermediateDirectories:YES
                                               attributes:nil
                                                    error:nil];
    
    _databasePath = [appSupportSubdirectory stringByAppendingPathComponent:@"registrosDB.sqlite"];
    NSLog(@"Ruta de la base de datos: %@", _databasePath);
}

- (BOOL)openDatabase {
    return sqlite3_open([_databasePath UTF8String], &_database) == SQLITE_OK;
}

- (void)closeDatabase {
    if (_database) {
        sqlite3_close(_database);
        _database = NULL;
    }
}

#pragma mark - Gestión de Base de Datos

- (BOOL)createDatabaseIfNeeded {
    if (![self openDatabase]) {
        NSLog(@"Error al abrir la base de datos");
        return NO;
    }
    
    NSString *createTableQuery = @"CREATE TABLE IF NOT EXISTS registro ("
                                "id INTEGER PRIMARY KEY AUTOINCREMENT, "
                                "cantidad REAL NOT NULL, "
                                "fecha TEXT NOT NULL)";
    
    char *error;
    BOOL success = sqlite3_exec(_database, [createTableQuery UTF8String], NULL, NULL, &error) == SQLITE_OK;
    
    if (!success) {
        NSLog(@"Error creando tabla: %s", error);
    } else {
        NSLog(@"Base de datos y tabla creadas/existen correctamente");
    }
    
    [self closeDatabase];
    return success;
}

#pragma mark - Operaciones CRUD

- (BOOL)insertRegistroWithCantidad:(double)cantidad fecha:(NSString *)fecha {
    if (![self openDatabase]) {
        return NO;
    }
    
    NSString *insertQuery = @"INSERT INTO registro (cantidad, fecha) VALUES (?, ?)";
    sqlite3_stmt *statement;
    
    BOOL success = NO;
    if (sqlite3_prepare_v2(_database, [insertQuery UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_double(statement, 1, cantidad);
        sqlite3_bind_text(statement, 2, [fecha UTF8String], -1, SQLITE_TRANSIENT);
        
        if (sqlite3_step(statement) == SQLITE_DONE) {
            success = YES;
            NSLog(@"Registro insertado: %.2f - %@", cantidad, fecha);
        } else {
            NSLog(@"Error insertando registro");
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return success;
}

- (NSArray *)getAllRegistros {
    if (![self openDatabase]) {
        return @[];
    }
    
    NSString *query = @"SELECT id, cantidad, fecha FROM registro ORDER BY fecha DESC";
    sqlite3_stmt *statement;
    NSMutableArray *registros = [NSMutableArray array];
    
    if (sqlite3_prepare_v2(_database, [query UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        while (sqlite3_step(statement) == SQLITE_ROW) {
            NSInteger registroId = sqlite3_column_int(statement, 0);
            double cantidad = sqlite3_column_double(statement, 1);
            const char *fechaChars = (const char *)sqlite3_column_text(statement, 2);
            NSString *fecha = fechaChars ? [NSString stringWithUTF8String:fechaChars] : @"";
            
            NSDictionary *registro = @{
                @"id": @(registroId),
                @"cantidad": @(cantidad),
                @"fecha": fecha
            };
            [registros addObject:registro];
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return [registros copy];
}

- (NSArray *)getRegistrosBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin {
    if (![self openDatabase]) {
        return @[];
    }
    
    NSString *query = @"SELECT id, cantidad, fecha FROM registro WHERE fecha BETWEEN ? AND ? ORDER BY fecha ASC";
    sqlite3_stmt *statement;
    NSMutableArray *registros = [NSMutableArray array];
    
    if (sqlite3_prepare_v2(_database, [query UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_text(statement, 1, [fechaInicio UTF8String], -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(statement, 2, [fechaFin UTF8String], -1, SQLITE_TRANSIENT);
        
        while (sqlite3_step(statement) == SQLITE_ROW) {
            NSInteger registroId = sqlite3_column_int(statement, 0);
            double cantidad = sqlite3_column_double(statement, 1);
            const char *fechaChars = (const char *)sqlite3_column_text(statement, 2);
            NSString *fecha = fechaChars ? [NSString stringWithUTF8String:fechaChars] : @"";
            
            NSDictionary *registro = @{
                @"id": @(registroId),
                @"cantidad": @(cantidad),
                @"fecha": fecha
            };
            [registros addObject:registro];
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return [registros copy];
}

- (BOOL)updateRegistroWithId:(NSInteger)registroId cantidad:(double)cantidad fecha:(NSString *)fecha {
    if (![self openDatabase]) {
        return NO;
    }
    
    NSString *updateQuery = @"UPDATE registro SET cantidad = ?, fecha = ? WHERE id = ?";
    sqlite3_stmt *statement;
    
    BOOL success = NO;
    if (sqlite3_prepare_v2(_database, [updateQuery UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_double(statement, 1, cantidad);
        sqlite3_bind_text(statement, 2, [fecha UTF8String], -1, SQLITE_TRANSIENT);
        sqlite3_bind_int(statement, 3, (int)registroId);
        
        if (sqlite3_step(statement) == SQLITE_DONE) {
            success = YES;
            NSLog(@"Registro actualizado: ID %ld - %.2f - %@", (long)registroId, cantidad, fecha);
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return success;
}

- (BOOL)deleteRegistroWithId:(NSInteger)registroId {
    if (![self openDatabase]) {
        return NO;
    }
    
    NSString *deleteQuery = @"DELETE FROM registro WHERE id = ?";
    sqlite3_stmt *statement;
    
    BOOL success = NO;
    if (sqlite3_prepare_v2(_database, [deleteQuery UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_int(statement, 1, (int)registroId);
        
        if (sqlite3_step(statement) == SQLITE_DONE) {
            success = YES;
            NSLog(@"Registro eliminado: ID %ld", (long)registroId);
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return success;
}

#pragma mark - Métodos Específicos

- (double)totalConsumidoBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin {
    if (![self openDatabase]) {
        return 0.0;
    }
    
    NSString *query = @"SELECT SUM(cantidad) FROM registro WHERE fecha BETWEEN ? AND ?";
    sqlite3_stmt *statement;
    double total = 0.0;
    
    if (sqlite3_prepare_v2(_database, [query UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_text(statement, 1, [fechaInicio UTF8String], -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(statement, 2, [fechaFin UTF8String], -1, SQLITE_TRANSIENT);
        
        if (sqlite3_step(statement) == SQLITE_ROW) {
            total = sqlite3_column_double(statement, 0);
        }
        sqlite3_finalize(statement);
    }
    
    [self closeDatabase];
    return total;
}

#pragma mark - Métodos para Estadísticas

- (NSArray *)getRegistrosUltimaSemana {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSDate *hoy = [NSDate date];
    NSDate *haceUnaSemana = [hoy dateByAddingTimeInterval:-7 * 24 * 60 * 60];
    
    NSString *fechaFin = [dateFormatter stringFromDate:hoy];
    NSString *fechaInicio = [dateFormatter stringFromDate:haceUnaSemana];
    
    return [self getRegistrosBetweenFechaInicio:fechaInicio fechaFin:fechaFin];
}

- (NSArray *)getRegistrosUltimoMes {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSDate *hoy = [NSDate date];
    NSDate *haceUnMes = [hoy dateByAddingTimeInterval:-30 * 24 * 60 * 60];
    
    NSString *fechaFin = [dateFormatter stringFromDate:hoy];
    NSString *fechaInicio = [dateFormatter stringFromDate:haceUnMes];
    
    return [self getRegistrosBetweenFechaInicio:fechaInicio fechaFin:fechaFin];
}

- (double)totalConsumidoUltimaSemana {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSDate *hoy = [NSDate date];
    NSDate *haceUnaSemana = [hoy dateByAddingTimeInterval:-7 * 24 * 60 * 60];
    
    NSString *fechaFin = [dateFormatter stringFromDate:hoy];
    NSString *fechaInicio = [dateFormatter stringFromDate:haceUnaSemana];
    
    return [self totalConsumidoBetweenFechaInicio:fechaInicio fechaFin:fechaFin];
}

- (double)totalConsumidoUltimoMes {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSDate *hoy = [NSDate date];
    NSDate *haceUnMes = [hoy dateByAddingTimeInterval:-30 * 24 * 60 * 60];
    
    NSString *fechaFin = [dateFormatter stringFromDate:hoy];
    NSString *fechaInicio = [dateFormatter stringFromDate:haceUnMes];
    
    return [self totalConsumidoBetweenFechaInicio:fechaInicio fechaFin:fechaFin];
}

- (NSDictionary *)consumoAgrupadoPorDiaUltimaSemana {
    NSArray *registros = [self getRegistrosUltimaSemana];
    NSMutableDictionary *consumoPorDia = [NSMutableDictionary dictionary];
    
    for (NSDictionary *registro in registros) {
        NSString *fecha = registro[@"fecha"];
        double cantidad = [registro[@"cantidad"] doubleValue];
        
        NSNumber *cantidadActual = consumoPorDia[fecha];
        if (cantidadActual) {
            consumoPorDia[fecha] = @(cantidadActual.doubleValue + cantidad);
        } else {
            consumoPorDia[fecha] = @(cantidad);
        }
    }
    
    return [consumoPorDia copy];
}

- (NSDictionary *)consumoAgrupadoPorSemanaUltimoMes {
    NSArray *registros = [self getRegistrosUltimoMes];
    NSMutableDictionary *consumoPorSemana = [NSMutableDictionary dictionary];
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    for (NSDictionary *registro in registros) {
        NSString *fechaStr = registro[@"fecha"];
        NSDate *fecha = [dateFormatter dateFromString:fechaStr];
        double cantidad = [registro[@"cantidad"] doubleValue];
        
        if (!fecha) continue;
        
        NSDateComponents *components = [calendar components:NSCalendarUnitWeekOfYear fromDate:fecha];
        NSInteger semana = components.weekOfYear;
        NSString *claveSemana = [NSString stringWithFormat:@"Semana %ld", (long)semana];
        
        NSNumber *cantidadActual = consumoPorSemana[claveSemana];
        if (cantidadActual) {
            consumoPorSemana[claveSemana] = @(cantidadActual.doubleValue + cantidad);
        } else {
            consumoPorSemana[claveSemana] = @(cantidad);
        }
    }
    
    return [consumoPorSemana copy];
}

- (double)totalConsumidoHoy {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *hoy = [dateFormatter stringFromDate:[NSDate date]];
    
    return [self totalConsumidoBetweenFechaInicio:hoy fechaFin:hoy];
}

- (NSDictionary *)consumoAgrupadoPorDiaUltimos30Dias {
    if (![self openDatabase]) {
        return @{};
    }
    
    // Calcular fechas: hoy y hace 30 días
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSDate *hoy = [NSDate date];
    NSDate *hace30Dias = [hoy dateByAddingTimeInterval:-30 * 24 * 60 * 60];
    
    NSString *fechaInicio = [dateFormatter stringFromDate:hace30Dias];
    NSString *fechaFin = [dateFormatter stringFromDate:hoy];
    
    NSLog(@"📅 Buscando registros desde %@ hasta %@", fechaInicio, fechaFin);
    
    // Query para obtener registros de los últimos 30 días
    NSString *query = @"SELECT fecha, SUM(cantidad) as total FROM registro WHERE fecha BETWEEN ? AND ? GROUP BY fecha ORDER BY fecha ASC";
    sqlite3_stmt *statement;
    NSMutableDictionary *consumoPorDia = [NSMutableDictionary dictionary];
    
    if (sqlite3_prepare_v2(_database, [query UTF8String], -1, &statement, NULL) == SQLITE_OK) {
        sqlite3_bind_text(statement, 1, [fechaInicio UTF8String], -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(statement, 2, [fechaFin UTF8String], -1, SQLITE_TRANSIENT);
        
        while (sqlite3_step(statement) == SQLITE_ROW) {
            const char *fechaChars = (const char *)sqlite3_column_text(statement, 0);
            double total = sqlite3_column_double(statement, 1);
            
            if (fechaChars) {
                NSString *fecha = [NSString stringWithUTF8String:fechaChars];
                
                // Convertir a formato de display más corto (MM/dd)
                NSDate *fechaDate = [dateFormatter dateFromString:fecha];
                NSDateFormatter *displayFormatter = [[NSDateFormatter alloc] init];
                [displayFormatter setDateFormat:@"MM/dd"];
                NSString *fechaDisplay = [displayFormatter stringFromDate:fechaDate];
                
                consumoPorDia[fechaDisplay] = @(total);
                NSLog(@"📊 Día %@: %.2f litros", fechaDisplay, total);
            }
        }
        sqlite3_finalize(statement);
    } else {
        NSLog(@"❌ Error en la consulta SQL");
    }
    
    [self closeDatabase];
    
    // Completar los días faltantes con cero
    NSMutableDictionary *consumoCompleto = [self completarDiasFaltantes:consumoPorDia desdeFecha:hace30Dias hastaFecha:hoy];
    
    return [consumoCompleto copy];
}

- (NSMutableDictionary *)completarDiasFaltantes:(NSDictionary *)consumoPorDia desdeFecha:(NSDate *)fechaInicio hastaFecha:(NSDate *)fechaFin {
    NSMutableDictionary *consumoCompleto = [NSMutableDictionary dictionary];
    
    NSDateFormatter *displayFormatter = [[NSDateFormatter alloc] init];
    [displayFormatter setDateFormat:@"MM/dd"];
    
    NSDateFormatter *dbFormatter = [[NSDateFormatter alloc] init];
    [dbFormatter setDateFormat:@"yyyy-MM-dd"];
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *currentDate = [fechaInicio copy];
    
    // Iterar por cada día del rango
    while ([currentDate compare:fechaFin] <= 0) {
        NSString *fechaDisplay = [displayFormatter stringFromDate:currentDate];
        NSString *fechaDB = [dbFormatter stringFromDate:currentDate];
        
        // Si existe consumo para este día, usarlo, sino cero
        if (consumoPorDia[fechaDisplay]) {
            consumoCompleto[fechaDisplay] = consumoPorDia[fechaDisplay];
        } else {
            consumoCompleto[fechaDisplay] = @0.0;
        }
        
        // Avanzar al siguiente día
        currentDate = [calendar dateByAddingUnit:NSCalendarUnitDay value:1 toDate:currentDate options:0];
    }
    
    return consumoCompleto;
}

- (void)dealloc {
    [self closeDatabase];
}

@end
