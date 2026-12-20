static NSURL *shuffledPlaylist(void) {
 NSFileManager *fm=NSFileManager.defaultManager;
 NSString *root=setting(@"PlaylistDirectory", @"~/Library/Application Support/IINAPlayKey");
 NSString *folder=setting(@"MusicFolder", @"~/Music");
 if(!folder.isAbsolutePath || !root.isAbsolutePath || [folder rangeOfCharacterFromSet:NSCharacterSet.newlineCharacterSet].location!=NSNotFound)return nil;
 NSArray *files=[fm contentsOfDirectoryAtPath:folder error:NULL];
 NSSet *types=[NSSet setWithArray:[@"flac mp3 m4a aac alac wav aiff aif ogg opus ape wma" componentsSeparatedByString:@" "]];
 NSMutableArray *songs=[NSMutableArray array];
 for(NSString *f in files){
  if([f hasPrefix:@"."]||![types containsObject:f.pathExtension.lowercaseString]||![f.lastPathComponent isEqual:f]||[f rangeOfCharacterFromSet:NSCharacterSet.newlineCharacterSet].location!=NSNotFound)continue;
  BOOL isDirectory=NO;
  if([fm fileExistsAtPath:[folder stringByAppendingPathComponent:f] isDirectory:&isDirectory] && !isDirectory) [songs addObject:f];
 }
 if(!songs.count || ![fm createDirectoryAtPath:root withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:NULL])return nil;
 for(NSUInteger i=songs.count;i>1;i--)[songs exchangeObjectAtIndex:i-1 withObjectAtIndex:arc4random_uniform((uint32_t)i)];
 NSMutableString *list=[NSMutableString stringWithString:@"#EXTM3U\n"];
 for(NSString *f in songs)[list appendFormat:@"%@\n",[folder stringByAppendingPathComponent:f]];
 NSString *out=[root stringByAppendingPathComponent:@"shuffle.m3u8"];
 if(![list writeToFile:out atomically:YES encoding:NSUTF8StringEncoding error:NULL])return nil;
 return [NSURL fileURLWithPath:out];
}
