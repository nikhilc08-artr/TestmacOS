// header

#import <Foundation/Foundation.h>
#import <Cocoa/Cocoa.h>
#import <MetalKit/MetalKit.h>
#import "MathLibrary.h"

// create structure for uniform to match structure in the shader

typedef struct 
{
	matrix_float4x4 modelViewProjectionMatrix;
	
	
// Window.m:15:13: error: expected ';' after top level declarator
} MVPUniform;


// Macros
#define WINWIDTH 800
#define WINHEIGHT 600

char gszLogFileName[] = "Log.txt";

FILE *gpFILE = NULL;

// forward interface declarations

@interface AppDelegate : NSObject<
NSApplicationDelegate, NSWindowDelegate>
@end

@interface MyMTKView : MTKView <MTKViewDelegate>
@end

// entry point function
int main(int argc, const char* argv[])
{
	// code
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc]init];
	
	NSApp = [NSApplication sharedApplication];
	
	[NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
	
	[NSApp setDelegate:[[AppDelegate alloc]init]];
	
	[NSApp run];
	
	[pool release];
	
	return(0);
	


}

// AppDelegate interface implementation


@implementation AppDelegate
{

	@private
	// variables
	NSWindow *window;
	MyMTKView *view;

}


-(void)applicationDidFinishLaunching:(NSNotification*)notification
{
	// code
	
	// log file code
	NSBundle *appBundle = [NSBundle mainBundle];
	NSString *appDirectoryName = [appBundle bundlePath];
	
	NSString *parentDirectoryPath = [appDirectoryName stringByDeletingLastPathComponent];
	
	NSString *logFileNameWithPath = [NSString stringWithFormat : @ "%@/%s", parentDirectoryPath, gszLogFileName];

	const char *pszLogFileNameWithPath = [logFileNameWithPath cStringUsingEncoding : NSASCIIStringEncoding];
	
	gpFILE = fopen(pszLogFileNameWithPath, "w");
	
	if (gpFILE == NULL)
	{
		NSLog(@ "Log File Cannot be created");
		// printf("Cannot create log file\n");
		[self release];
		[NSApp terminate : self];
		return;
	
	}
	else
	{
		fprintf(gpFILE, "Program Started Successfully\n");
	}	
	
	// create the window
	// rectangle
	
	NSRect win_rect = NSMakeRect(0.0, 0.0, WINWIDTH, WINHEIGHT);
	
	window = [[NSWindow alloc]initWithContentRect:win_rect
	styleMask:NSWindowStyleMaskTitled|
	NSWindowStyleMaskClosable|
	NSWindowStyleMaskMiniaturizable|
	NSWindowStyleMaskResizable
	backing:NSBackingStoreBuffered
	defer:NO];
	
	[window setTitle:@"NDC:macOS Window"];
	[window center];
	[window setBackgroundColor: [NSColor blackColor]];
	
	// metal multi monitoring support karto, tyala apan performance sathi ani aaplya option pahije multi monitoring sathi, ek flag deto.
	// to support fullscreen of the primary monitor among multi monitor display
	
	[window setCollectionBehavior: NSWindowCollectionBehaviorFullScreenPrimary];
	
	// create View
	view = [[MyMTKView alloc]initWithFrame:win_rect];
	
	// set above view as content view
	[window setContentView : view];
	
	[window setDelegate : self];
	
	[window makeKeyAndOrderFront : self];
	
	// this two lines recommended for metal and by metal
	

	
	
	// tell NSApp to activate this window ignoring other window
	
	[NSApp activateIgnoringOtherApps:YES];
	
}

-(void)applicationWillTerminate:(NSNotification*)notification
{
	// code
	
	
	
	if (gpFILE)
    {
        fprintf(gpFILE, "uninitialize() --> Program terminated Successfully\n");
        fclose(gpFILE);
        
        gpFILE = NULL;
    }

}

-(void)windowWillClose:(NSNotification*)notification
{
	// code
	
	
	[NSApp terminate:self];

}

-(void)dealloc
{
	// code
	[view release];
	[window release];	
	[super dealloc];
	
}
@end


// MyMTKView implementation

@implementation MyMTKView
{
	@private
	id<MTLDevice> metalDevice;		// metalDevice cha object tayar kar MTLDevice type cha
	
	
	id<MTLCommandQueue> metalCommandQueue;
	
	MTLViewport metalViewport;
	
	MTLClearColor metalClearColor;
	
	
	id<MTLLibrary> metalLibrary;

	id<MTLRenderPipelineState> metalRenderPipelineState;
	
	matrix_float4x4 perspectiveProjectionMatrix;
	
	id<MTLBuffer> metalBuffer_position_triangle;
	
	id<MTLBuffer> metalBuffer_mvpUniform_triangle;
	
	id<MTLBuffer> metalBuffer_color_triangle;
	
	id<MTLBuffer> metalBuffer_position_rectangle;
	
	id<MTLBuffer> metalBuffer_mvpUniform_rectangle;
	
	id<MTLBuffer> metalBuffer_color_rectangle;
	
	

}

-(id)initWithFrame:(NSRect)frame
{
	// code
	
	self = [super initWithFrame:frame];
	
	if (self)
    {
		// set content view of this view's window to self
		
		[[self window] setContentView : self];
		
		// set auto resizing
		[self setAutoresizingMask : NSViewWidthSizable | NSViewHeightSizable];

		// set this view as its own
		
		[self setDelegate : self];
		
		// initialize metal
		
		[self initMetal];

    }
    return(self);
	
	


}

-(void)initMetal
{
	// code
	
	// get metalInfo
	[self printMetalInfo];
	
	// create system default metal device
	metalDevice = MTLCreateSystemDefaultDevice();
	
	// set above device as view's device

	[self setDevice : metalDevice];
	
	// fprintf(gpFILE, "metal device : %s\n", [[metalDevice name]UTF8String]);
	
	// create device's command queue
	
	metalCommandQueue = [metalDevice newCommandQueue];
	
	// call printMetalInfo
	
	//[self printMetalInfo];
	
	// set this view's fixel format
	
	[self setColorPixelFormat : MTLPixelFormatBGRA8Unorm];
	
	
	NSString *metalShaderSourceCode = 
	@"#include <metal_stdlib>\n"		
	// MSL metal shading language specification madhe hi standard library ahe
	"using namespace metal;\n"
	// c++ syntax ahe mhnun namespace ahe. MSL is c++ compliant
	"struct Uniform\n"
	"{\n"
		"float4x4 modelViewProjectionMatrix;\n"
		
	"};\n"
	
	"struct Vertex\n"
	"{\n"
		"float4 position [[position]]; \n"
		"float4 color;\n"
	"};\n"
		
	
	// vertex shader
	"vertex Vertex vertex_main(const device packed_float3 *vertices [[buffer(0)]], const device packed_float3 *colors [[buffer(1)]], constant Uniform *uniform [[buffer(2)]], unsigned int vertexID [[vertex_id]])\n"
	// vertex --> shader type
	// float4 --> return type
	// vertex_main --> main method of vertex
	// 1st parameter --> const device, packed_float3 haan packed ahe, without any padding, internal MSL tharavata,
	// attribute cha square bracket not an array, buffer(0) mhanje 1st parameter, buffer mhnun yetoy  
	// 2nd --> const Uniform - const aapla Uniform structure type, buffer mhnun yetoy 2nd parameter
	"{\n"
	
		"Vertex output;\n"
		
		"output.position = uniform -> modelViewProjectionMatrix * float4(float3(vertices[vertexID]), 1.0);\n"
		"output.color = float4(float3(colors[vertexID]), 1.0);\n"
		
		"return(output);\n"
	"}\n"
	// fragment shader
	"fragment float4 fragment_main(Vertex input [[stage_in]])\n"
	// stage_in --> Vertex shader cha output in mhnun gheto ahe
	"{\n"
		"float4 color = input.color;\n"
		"return(color);\n"
		
	"}\n";

	/*NSString* metalShaderSourceCode=
    @"#include<metal_stdlib>\n"
     "using namespace metal;\n"
     "struct Uniform\n"
     "{\n"
         "float4x4 modelViewProjectionMatrix_;\n"
     "};\n"
     "vertex float4 vertex_main(const device packed_float3 *vertices [[buffer(0)]],constant Uniform *uniform [[buffer(1)]],unsigned int vertexId [[vertex_id]])\n"
     "{\n"
        "float4 position_ = uniform->modelViewProjectionMatrix_ * float4(float3(vertices[vertexId]),1.0);\n"
     "return (position_);\n"
     "}\n"


     "fragment float4 fragment_main(void)\n"
     "{\n"
        "float4 color_ = float4(1.0,1.0,1.0,1.0);\n"
        "return (color_);\n"
     "}\n";*/
	
	
	// create shader library from above shader string
	
	NSError *err = nil;
	metalLibrary = [metalDevice newLibraryWithSource : metalShaderSourceCode options : nil error : &err];
	
	if (metalLibrary == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create shaderLibrary due to %s\n", [[err localizedDescription]UTF8String]);
		
		// localizedDescription - ya system chi ji language ahe tyat error de. Aaplya case madhe English madhe deil.
		
		return;
	}
  
	
	// create vertex function to run vertex shader in above metal library
	
	//Window.m:317:83: error: expected ']'
	//id<MTLFunction> metal_vertex_shader_function = [metalLibrary newFunctionWithName @"vertex_main"];
	//12Dec2026: ERROR: colon(:) was missing after newFunctionWithName
	id<MTLFunction> metal_vertex_shader_function = [metalLibrary newFunctionWithName:@"vertex_main"];
	
	if (metal_vertex_shader_function == nil)
	{
		fprintf(gpFILE, "initMetal() --> Vertex Shader function creation failed\n");
		
		return;
		
	}
	else
	{
		fprintf(gpFILE, "initMetal() --> Vertex Shader function creation Success\n");
	}
	
	// create fragment function to run vertex shader in above metal library
	
	
	//12Dec2026: ERROR: colon(:) was missing after newFunctionWithName
	//id<MTLFunction> metal_fragment_shader_function = [metalLibrary newFunctionWithName @"fragment_main"];
	id<MTLFunction> metal_fragment_shader_function = [metalLibrary newFunctionWithName:@"fragment_main"];
	
	if (metal_fragment_shader_function == nil)
	{
		fprintf(gpFILE, "initMetal() --> Fragment Shader function creation failed\n");
		
		return;
		
	}
	else
	{
		fprintf(gpFILE, "initMetal() --> Fragment Shader function creation Success\n");
	}
	
	// create the render pipeline state
	
	MTLRenderPipelineDescriptor *metalRenderPipelineDescriptor = [[MTLRenderPipelineDescriptor alloc]init];
	
	metalRenderPipelineDescriptor.vertexFunction = metal_vertex_shader_function;
	
	metalRenderPipelineDescriptor.fragmentFunction = metal_fragment_shader_function;
	
	metalRenderPipelineDescriptor.colorAttachments[0].pixelFormat = [self colorPixelFormat];
	
	err = nil;
	
	//metalRenderPipelineState = [metalDevice newRenderPipelineStateWithDescriptor : metalRenderPipelineDescriptor error : @err];
	metalRenderPipelineState = [metalDevice newRenderPipelineStateWithDescriptor : metalRenderPipelineDescriptor error:&err];
	
	if (metalRenderPipelineState == nil)
	{
		fprintf(gpFILE, "initMetal() --> metal pipeline state failed due to %s\n", [[err localizedDescription]UTF8String]);
		
		// localizedDescription - ya system chi ji language ahe tyat error de. Aaplya case madhe English madhe deil.
		
		return;
	}
	
	// triangle
	
	// declare position array 
	
	const float trianglePositions [] = { 0.0f, 1.0f, 0.0f,
										-1.0f, -1.0f, 0.0f,
										1.0f, -1.0f, 0.0f};
	
	const float triangleColor [] = { 1.0f, 0.0f, 0.0f,	// Red
									0.0f, 1.0f, 0.0f,	// Green
									0.0f, 0.0f, 1.0f	// Blue
									};
	
	
	// create metal buffer for above position array
	
	metalBuffer_position_triangle = [metalDevice newBufferWithBytes : trianglePositions length : sizeof(trianglePositions) options : MTLResourceCPUCacheModeDefaultCache];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_position_triangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create position buffer for triangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating position buffer for triangle\n");
		
	}
	
	
	// create metal buffer for above color array
	
	metalBuffer_color_triangle = [metalDevice newBufferWithBytes : triangleColor length : sizeof(triangleColor) options : MTLResourceCPUCacheModeDefaultCache];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_color_triangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create color buffer for triangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating color buffer for triangle\n");
		
	}
	
	
	// create metal buffer for above uniform array
	
	metalBuffer_mvpUniform_triangle = [metalDevice newBufferWithLength : sizeof(MVPUniform) options : 0];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_mvpUniform_triangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create uniform buffer for triangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating uniform buffer for triangle\n");
		
	}
	
	// rectangle
	
	
	// declare position array 
	
	const float rectanglePositions [] = { 
										// triangle 1
										1.0f, 1.0f, 0.0f, 	// right top
										-1.0f, 1.0f, 0.0f, 	// left top
										1.0f, -1.0f, 0.0f, 	// right bottom
										
										// triangle 2
										1.0f, -1.0f, 0.0f,	// right bottom
										-1.0f, 1.0f, 0.0f,	// left top
										-1.0f, -1.0f, 0.0	// left bottom
										};
	
	const float rectangleColor [] = { 0.0f, 0.0f, 1.0f,	
									0.0f, 0.0f, 1.0f,	
									0.0f, 0.0f, 1.0f,
									
									0.0f, 0.0f, 1.0f,	
									0.0f, 0.0f, 1.0f,	
									0.0f, 0.0f, 1.0f									
									};
	
	
	
	// create metal buffer for above position array
	
	metalBuffer_position_rectangle = [metalDevice newBufferWithBytes : rectanglePositions length : sizeof(rectanglePositions) options : MTLResourceCPUCacheModeDefaultCache];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_position_rectangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create position buffer for rectangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating position buffer for rectangle\n");
		
	}
	
	// create metal buffer for above color array
	
	metalBuffer_color_rectangle = [metalDevice newBufferWithBytes : rectangleColor length : sizeof(rectangleColor) options : MTLResourceCPUCacheModeDefaultCache];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_color_rectangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create color buffer for rectangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating color buffer for rectangle\n");
		
	}
	
	
	// create metal buffer for above uniform array
	
	metalBuffer_mvpUniform_rectangle = [metalDevice newBufferWithLength : sizeof(MVPUniform) options : 0];
	
	// CacheMode konta DefaultCache
	
	if (metalBuffer_mvpUniform_rectangle == nil)
	{
		fprintf(gpFILE, "initMetal() --> failed to create uniform buffer for rectangle\n");
		
	}else
	{
		fprintf(gpFILE, "initMetal() --> success with  creating uniform buffer for rectangle\n");
		
	}
	
	
	// set clearColor
	
	metalClearColor = MTLClearColorMake(0.0, 0.0, 0.0, 1.0);
	
	
    
    perspectiveProjectionMatrix = identity(); // MathLibrary madhe ahe he function
    
	// warm call to resize
	[self mtkView : self drawableSizeWillChange : [self drawableSize]];
	
}

- (void)printMetalInfo
{
	// variable declarations
	int nDevices = -1;
	
	// code
	
	fprintf(gpFILE, "-----------------------------------------------------------\n");
	fprintf(gpFILE,"printMetalInfo() --> Metal Info\n");
	
	// iterate through all metal capable devices to get there Info/properties
	
	// first get the no of metal capable devices in the system
	
	
	NSArray<id<MTLDevice>> *devices = MTLCopyAllDevices();
	
	nDevices = (int)[devices count];
	
	fprintf(gpFILE, "printMetalInfo() --> no of metal capable devices = %d\n", nDevices);
	
	
	for (int i = 0; i < nDevices; i++)
	{
		
		// name of the device
		
		//fprintf(gpFILE, "printMetalInfo() --> name = $s\n", [[devices[i] name] UTF8String]);
		//12Dec2026: ERROR:
		fprintf(gpFILE, "printMetalInfo() --> name = %s\n", [[devices[i] name] UTF8String]);
		
		
		// whether this device is low powered capable or not (battery power var chalnare) 
		
		if ([devices[i] isLowPower] == YES)
		{
			fprintf(gpFILE, "printMetalInfo() --> Low Power : YES\n");
			
		}
		else 			
		{
			fprintf(gpFILE, "printMetalInfo() --> Low Power : NO\n");
			
		}
			
			
		// whether this metal device headless or not (monitor lavla ka nahi or GPU ahe ka nahi)
	
		//if ([devices[i] isHeadLess] == YES)
		//12Dec2026: ERROR:
		if ([devices[i] isHeadless] == YES)
		{
			fprintf(gpFILE, "printMetalInfo() --> headless : YES\n");
			
		}
		else
		{
			fprintf(gpFILE, "printMetalInfo() --> headless : NO\n");
		}
		
		// highest supported feature set for this metal device
		
		if ([devices[i] supportsFamily:MTLGPUFamilyMac2] == YES)
		{
			fprintf(gpFILE, "printMetalInfo() --> MTLGPUFamilyMac2\n");
		}
		
	}
	
	
	

	//printf(gpFILE, "-----------------------------------------------------------\n");
	//12Dec2026: ERROR: 
	fprintf(gpFILE, "-----------------------------------------------------------\n");
	

}

// overwritten implementation MTKViewDelegate's mtkView method

-(void)mtkView : (nonnull MTKView *)view drawableSizeWillChange : (CGSize)size
{
	// code
	
	CGFloat width = size.width;
	CGFloat height = size.height;
	
	if (height <= 0)
	{
		height = 1.0;
	}
	
	// initialize metal viewport
	metalViewport.originX = 0.0;
	metalViewport.originY = 0.0;
	metalViewport.width = width;
	metalViewport.height = height;
	metalViewport.znear = 0.0;
	metalViewport.zfar = 1.0;

	// set perspectiveProjectionMatrix
	
	
	perspectiveProjectionMatrix = perspective_projection((45.0f * M_PI/180.0f),			// angle in radian
														  (float)metalViewport.width/(float)metalViewport.height,
														  0.1f,
														  100.0f);
																
		
	
	

}


// overwritten implementation of MTKViewDelegate's drawMethod

-(void) drawInMTKView : (nonnull MTKView*)view
{
	// code
	
	matrix_float4x4 modelViewMatrix = identity();
	
	matrix_float4x4 modelViewProjectionMatrix = identity();
	
	// translation vector
	
	vector_float3 translation_vector_triangle = {-1.5f, 0.0f, -5.0f};
	vector_float3 translation_vector_rectangle = {1.5f, 0.0f, -5.0f};
	
	
	
	
	
	// get the drawable means view
	id<CAMetalDrawable> drawable = [self currentDrawable];
	
	// ask renderpass, metal will provide renderpass
	
	MTLRenderPassDescriptor* metalRenderpassDescriptor = [self currentRenderPassDescriptor];
	
	if (drawable == nil || metalRenderpassDescriptor == nil)
	{
		return;
		
	}
	
	// set renderpass descriptor's color attachment as a color and b texture
	
	metalRenderpassDescriptor.colorAttachments[0].clearColor = metalClearColor;
	
	metalRenderpassDescriptor.colorAttachments[0].texture = [drawable texture];
	
	// create a metal command buffer to hold metal rendering commands
	
	id<MTLCommandBuffer>metalCommandBuffer = [metalCommandQueue commandBuffer];
	
	// create metal command encoder from above metal command buffer
	
	id<MTLRenderCommandEncoder> metalRenderCommandEncoder = [metalCommandBuffer renderCommandEncoderWithDescriptor : metalRenderpassDescriptor];
	
	// set viewport of metalRenderCommandEncoder
	
	[metalRenderCommandEncoder setViewport : metalViewport];
	
	// set render pipeline state
	
	[metalRenderCommandEncoder setRenderPipelineState : metalRenderPipelineState];
	
	// triangle
	
	// tranformations
	
	// do the translation
	
	modelViewMatrix = translation(translation_vector_triangle);
	
	modelViewProjectionMatrix = matrix_multiply(perspectiveProjectionMatrix, modelViewMatrix);
	
	// send this modelViewProjectionMatrix to the shader
	
	MVPUniform *mvp_uniform = [metalBuffer_mvpUniform_triangle contents];
	// contents method ek pointer return karte to apan catch kela ahe mvp_uniform madhe 
	
	mvp_uniform -> modelViewProjectionMatrix = modelViewProjectionMatrix;
	
	// set position buffer 
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_position_triangle offset : 0 atIndex : 0];
	
	
	// set color buffer 
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_color_triangle offset : 0 atIndex : 1];
	
	
	// set MVPUniform buffer
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_mvpUniform_triangle offset : 0 atIndex : 2];
	
	// draw the geometry
	
	[metalRenderCommandEncoder drawPrimitives : MTLPrimitiveTypeTriangle vertexStart : 0 vertexCount : 3 instanceCount : 1 ];
	
	
	// rectangle
	
	// set triangle winding order
    [metalRenderCommandEncoder setFrontFacingWinding : MTLWindingCounterClockwise];
	
	// tranformations
	
	// do the translation
	
	modelViewMatrix = translation(translation_vector_rectangle);
	
	modelViewProjectionMatrix = matrix_multiply(perspectiveProjectionMatrix, modelViewMatrix);
	
	// send this modelViewProjectionMatrix to the shader
	
	mvp_uniform = [metalBuffer_mvpUniform_rectangle contents];
	// contents method ek pointer return karte to apan catch kela ahe mvp_uniform madhe 
	
	mvp_uniform -> modelViewProjectionMatrix = modelViewProjectionMatrix;
	
	// set position buffer 
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_position_rectangle offset : 0 atIndex : 0];
	
	// set color buffer 
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_color_rectangle offset : 0 atIndex : 1];
	
	
	// set MVPUniform buffer
	
	[metalRenderCommandEncoder setVertexBuffer : metalBuffer_mvpUniform_rectangle offset : 0 atIndex : 2];
	
	// draw the geometry
	
	[metalRenderCommandEncoder drawPrimitives : MTLPrimitiveTypeTriangle vertexStart : 0 vertexCount : 3 instanceCount : 1 ];
	
	[metalRenderCommandEncoder drawPrimitives : MTLPrimitiveTypeTriangle vertexStart : 3 vertexCount : 3 instanceCount : 1 ];
	
	
	
	
	// here there should be our metal drawing
	
	
	// end command encoding
	
	[metalRenderCommandEncoder endEncoding];
	
	// tell the command buffer to present the current drawable 
	[metalCommandBuffer presentDrawable : drawable];
	
	// commit the encoded command buffer
	
	[metalCommandBuffer commit];


}

-(BOOL)acceptsFirstResponder
{
    // code
    
    [[self window ]makeFirstResponder : self];
    
    return(YES);
}

-(void)keyDown:(NSEvent *)event
{
    // code
    
    int key = (int)[[event characters]characterAtIndex:0];
    
    switch(key)
    {
        case 27:        // for escape
			[NSApp terminate : self];
            break;
            
		case 'F':
		case 'f':
			[[self window ] toggleFullScreen : self];
			break;
            
        default:
            break;
    }
    
}

-(void)mouseDown : (NSEvent *)event
{

    
    [self setNeedsDisplay : YES];   // this is similar to invalidate rect in windows
}


-(void)rightMouseDown : (NSEvent *)event
{
    [self setNeedsDisplay : YES];
}

-(void)dealloc
{
	
	// code
	
	if (metalBuffer_mvpUniform_rectangle)
	{
		[metalBuffer_mvpUniform_rectangle release];
		metalBuffer_mvpUniform_rectangle = nil;
	}
	
	if (metalBuffer_color_rectangle)
	{
		[metalBuffer_color_rectangle release];
		metalBuffer_color_rectangle = nil;
	}
	
	
	if (metalBuffer_position_rectangle)
	{
		[metalBuffer_position_rectangle release];
		metalBuffer_position_rectangle = nil;
	}
	
	
	if (metalBuffer_mvpUniform_triangle)
	{
		[metalBuffer_mvpUniform_triangle release];
		metalBuffer_mvpUniform_triangle = nil;
	}
	
	if (metalBuffer_color_triangle)
	{
		[metalBuffer_color_triangle release];
		metalBuffer_color_triangle = nil;
	}
	
	
	if (metalBuffer_position_triangle)
	{
		[metalBuffer_position_triangle release];
		metalBuffer_position_triangle = nil;
	}
	
	if (metalRenderPipelineState)
	{
		[metalRenderPipelineState release];
		metalRenderPipelineState = nil;
		
	}
	
	if (metalLibrary)
	{
		[metalLibrary release];
		metalLibrary = nil;
		
	}
	
	
	if (metalCommandQueue)
	{
		[metalCommandQueue release];
		metalCommandQueue = nil;
	}
	
	if(metalDevice)
	{
		[metalDevice release];
		metalDevice = nil;
	}
	
	[super dealloc];
	
	
}

@end


