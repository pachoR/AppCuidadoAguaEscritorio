#import <Foundation/Foundation.h>
#import <sqlite3.h>

NS_ASSUME_NONNULL_BEGIN

@interface DatabaseManager : NSObject

+ (instancetype)sharedInstance;

- (BOOL)createDatabaseIfNeeded;
- (BOOL)insertRegistroWithCantidad:(double)cantidad fecha:(NSString *)fecha;
- (NSArray *)getAllRegistros;
- (NSArray *)getRegistrosBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin;
- (BOOL)updateRegistroWithId:(NSInteger)registroId cantidad:(double)cantidad fecha:(NSString *)fecha;
- (BOOL)deleteRegistroWithId:(NSInteger)registroId;
- (double)totalConsumidoBetweenFechaInicio:(NSString *)fechaInicio fechaFin:(NSString *)fechaFin;

@end

NS_ASSUME_NONNULL_END
