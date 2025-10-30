//
//  ViewController.m
//  AppCuidadoAguaEscritorio
//
//  Created by Alejandro Francisco Ruiz Guerrero on 29/10/25.
//

#import "ViewController.h"
#import "DatabaseManager.h"

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    DatabaseManager *dbManager = [DatabaseManager sharedInstance];
    [dbManager createDatabaseIfNeeded];
    // Do any additional setup after loading the view.
}


- (void)setRepresentedObject:(id)representedObject {
    [super setRepresentedObject:representedObject];

    // Update the view, if already loaded.
}


- (IBAction)stepper:(id)sender {
}
@end
