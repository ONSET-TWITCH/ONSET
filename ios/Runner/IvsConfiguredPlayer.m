#import "IvsConfiguredPlayer.h"

@protocol IvsLatencySettings
@property(readonly) double minBufferSeconds;
@property(readonly) double minBufferCeilingSeconds;
- (BOOL)setMinBufferSeconds:(double)seconds error:(NSError **)error;
- (BOOL)setMinBufferCeilingSeconds:(double)seconds error:(NSError **)error;
@end

@protocol IvsBufferSettings
@property(readonly) id lowLatency;
- (void)setLiveCatchUpSpeedUpEnabled:(BOOL)enabled;
@end

@protocol IvsSettings
@property(readonly) id bufferControl;
@end

@interface IVSPlayer (IvsConfiguredPlayer)
- (instancetype)initWithConfiguration:(id)configuration;
@end

static BOOL IvsAnswers(id object, SEL first, SEL second) {
  return [object respondsToSelector:first] && [object respondsToSelector:second];
}

static IVSPlayer *IvsTunedPlayer(BOOL speedUpCatchUp,
                                 NSNumber *minBufferSeconds,
                                 NSNumber *minBufferCeilingSeconds) {
  id settings = [[NSClassFromString(@"IVSPlayerConfiguration") alloc] init];
  id buffer = [settings respondsToSelector:@selector(bufferControl)]
                  ? [(id<IvsSettings>)settings bufferControl]
                  : nil;
  if (![IVSPlayer instancesRespondToSelector:@selector(initWithConfiguration:)] ||
      !IvsAnswers(buffer, @selector(lowLatency), @selector(setLiveCatchUpSpeedUpEnabled:))) {
    return nil;
  }
  [(id<IvsBufferSettings>)buffer setLiveCatchUpSpeedUpEnabled:speedUpCatchUp];
  id<IvsLatencySettings> latency = [(id<IvsBufferSettings>)buffer lowLatency];
  NSError *error = nil;
  if (minBufferSeconds != nil && ![latency setMinBufferSeconds:minBufferSeconds.doubleValue
                                                         error:&error]) {
    NSLog(@"OnsetIVS min buffer %@ rejected: %@", minBufferSeconds, error);
  }
  if (minBufferCeilingSeconds != nil &&
      ![latency setMinBufferCeilingSeconds:minBufferCeilingSeconds.doubleValue error:&error]) {
    NSLog(@"OnsetIVS buffer ceiling %@ rejected: %@", minBufferCeilingSeconds, error);
  }
  id<IvsLatencySettings> stored =
      [(id<IvsBufferSettings>)[(id<IvsSettings>)settings bufferControl] lowLatency];
  NSLog(@"OnsetIVS tuning speedUp=%d min=%.2f ceiling=%.2f", speedUpCatchUp,
        stored.minBufferSeconds, stored.minBufferCeilingSeconds);
  return [[IVSPlayer alloc] initWithConfiguration:settings];
}

IVSPlayer *IvsMakeConfiguredPlayer(BOOL speedUpCatchUp,
                                   NSNumber *minBufferSeconds,
                                   NSNumber *minBufferCeilingSeconds) {
  IVSPlayer *player = nil;
  @try {
    player = IvsTunedPlayer(speedUpCatchUp, minBufferSeconds, minBufferCeilingSeconds);
  } @catch (id exception) {
    NSLog(@"OnsetIVS tuning failed: %@", exception);
  }
  if (player != nil) return player;
  NSLog(@"OnsetIVS tuning unavailable, using the default player");
  return [[IVSPlayer alloc] init];
}
