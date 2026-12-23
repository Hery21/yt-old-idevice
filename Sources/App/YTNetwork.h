#import <Foundation/Foundation.h>

/// Sends a request. Calls `completion` once, on the main queue, with either data or an error.
/// Any answer but HTTP 200 is an error.
void YTSend(NSURLRequest *request, void (^completion)(NSData *data, NSError *error));
