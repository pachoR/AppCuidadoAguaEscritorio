#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DatabaseManager : NSObject

+ (instancetype)sharedInstance;

// Métodos básicos CRUD
- (BOOL)createDatabaseIfNeeded;
- (BOOL)insertRegistroWithCantidad:(double)cantidad fecha:(NSString *)fecha;
- (NSArray *)getAllRegistros;
- (NSArray *)getRegistrosBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin;
- (BOOL)updateRegistroWithId:(NSInteger)registroId cantidad:(double)cantidad fecha:(NSString *)fecha;
- (BOOL)deleteRegistroWithId:(NSInteger)registroId;
- (double)totalConsumidoBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin;
- (double)totalConsumidoHoy;
- (NSDictionary *)consumoAgrupadoPorDiaUltimos30Dias;
- (NSMutableDictionary *)completarDiasFaltantes;

// Métodos para estadísticas
- (NSArray *)getRegistrosUltimaSemana;
- (NSArray *)getRegistrosUltimoMes;
- (double)totalConsumidoUltimaSemana;
- (double)totalConsumidoUltimoMes;
- (NSDictionary *)consumoAgrupadoPorDiaUltimaSemana;
- (NSDictionary *)consumoAgrupadoPorSemanaUltimoMes;

@end

NS_ASSUME_NONNULL_END
