// header

#import <Foundation/Foundation.h>
#import <Cocoa/Cocoa.h>


#import <QuartzCore/CVDisplayLink.h>	// this for CoreVideo display		-- for gameloop
#import <QuartzCore/CAMetalLayer.h>		// metal based core animation layer	-- kontya surface sathi lagta

// header file for texture
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"




// vulkan related MoltenVK headers
#include <MoltenVK/mvk_vulkan.h>		// MoltonVK chi vulkan sathichi header file ahe

// vulkan related headers files
// macro

// ---------------------------------nikhil ---------------------------------------
// VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME is defined in the Vulkan beta header. You must define VK_ENABLE_BETA_EXTENSIONS before including vulkan.h
// #define VK_ENABLE_BETA_EXTENSIONS 
// --------------------------------nikhil-----------------------------------------





// the macro to allow vulkan header to be usable for macOS is VK_USE_PLATFORM_MACOS_MVK. Dont redefine this as it is already define in mvk_vulkan.h. And that is why its declarations before include of vulkan\vulkan.h header file
#include <vulkan/vulkan.h>

// --------------------------------nikhil-----------------------------------------


#ifndef VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME
#define VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME "VK_KHR_portability_subset"
#endif

// --------------------------------nikhil-----------------------------------------


// glm related macros and header files
#define GLM_FORCE_RADINS
#define GLM_FORCE_DEPTH_ZERO_TO_ONE
#include "glm/glm.hpp"						// hpp - ashi header file ahe jya madhe cpp specific ahe
#include "glm/gtc/matrix_transform.hpp"		//gtc - glm texture compression related because directory contains files related texture, texture compression



// Macros
#define WINWIDTH 800
#define WINHEIGHT 600


const char* gpSZAppname = "ARTR";

#define _ARRAYSIZE(x) (sizeof(x)/sizeof(x[0]))



// global function declarations

CVReturn displayLinkCallback(
		CVDisplayLinkRef,
		const CVTimeStamp *,
		const CVTimeStamp *,
		CVOptionFlags,
		CVOptionFlags *,
		void *);


VKAPI_ATTR VkBool32 VKAPI_CALL debugReportCallback(VkDebugReportFlagsEXT ,
                     VkDebugReportObjectTypeEXT ,
                     uint64_t ,
                     size_t ,
                     int32_t ,
                     const char* ,
                     const char* ,
                                                   void* );

// global variable declation
int winWidth = WINWIDTH;
int winHeight = WINHEIGHT;

BOOL bActiveWindow = NO;
BOOL bFullScreen = NO;
BOOL bWindowMinimized = NO;

char gszLogFileName[] = "Log.txt";

FILE *gpFILE = NULL;

NSView* gpView = nil;

// Vulkan related global variables
// instance extension related variable
uint32_t enableInstanceExtensionCount = 0;		// extension count 
// VK_KHR_SURFACE_EXTENSION_NAME and VK_EXT_METAL_SURFACE_EXTENSION_NAME and VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME and VK_EXT_DEBUG_REPORT_EXTENSION_NAME
const char* enabledInstanceExtensionNames_array[4] ;		// extension Names.


// Vulkan Instance
VkInstance vkInstance = (VkInstance)VK_NULL_HANDLE;

// Vulkan Presentation Surface Object
VkSurfaceKHR vkSurfaceKHR = (VkSurfaceKHR)VK_NULL_HANDLE;

// for vulkan physical device related global variables
VkPhysicalDevice vkPhysicalDevice_selected =(VkPhysicalDevice) VK_NULL_HANDLE;
uint32_t graphicsQueueFamilyIndex_selected = UINT32_MAX;
VkPhysicalDeviceMemoryProperties vkPhysicalDeviceMemoryProperties;

// printVkInfo step - 1
uint32_t physicalDeviceCount = 0;
VkPhysicalDevice* vkPhysicalDevice_array = NULL;


// device extension
// device extension related variable
uint32_t enableDeviceExtensionCount = 0;		// device extension count 
// VK_KHR_SWAPCHAIN_EXTENSION_NAME and VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME
const char* enabledDeviceExtensionNames_array[2] ;		// extension Names


// vulkan device related
VkDevice vkDevice = (VkDevice) VK_NULL_HANDLE;

// device queue
VkQueue vkQueue = (VkQueue) VK_NULL_HANDLE;

// Color Format and Color Space
VkFormat vkFormat_color = VK_FORMAT_UNDEFINED;
VkColorSpaceKHR vkColorSpaceKHR = VK_COLOR_SPACE_SRGB_NONLINEAR_KHR; 

// Presentation Mode
VkPresentModeKHR vkPresentModeKHR = VK_PRESENT_MODE_FIFO_KHR;

// Swapchain related global variables
// int winWidth = WIN_WIDTH;
// int winHeight = WIN_HEIGHT;

VkSwapchainKHR vkSwapchainKHR = (VkSwapchainKHR) VK_NULL_HANDLE;
VkExtent2D vkExtent2D_Swapchain;

// color images
// Swapchain Images and Swapchain Image Views related 

uint32_t swapchainImageCount = UINT32_MAX;
VkImage* swapchainImage_array = NULL;
VkImageView* swapchainImageView_array = NULL;

// for depth image
VkImage vkImage_depth = (VkImage) VK_NULL_HANDLE;
VkDeviceMemory vkDeviceMemory_depth = (VkDeviceMemory)VK_NULL_HANDLE;
VkImageView vkImageView_depth = (VkImageView) VK_NULL_HANDLE;
VkFormat vkFormat_depth = VK_FORMAT_UNDEFINED;



// Command Pool

VkCommandPool vkCommandPool = (VkCommandPool) VK_NULL_HANDLE;

// Command Buffers

VkCommandBuffer* vkCommandBuffer_array = NULL; 

// RenderPass

VkRenderPass vkRenderPass = (VkRenderPass) VK_NULL_HANDLE;

// No of Framebuffers should be equal to no of swapchain images
VkFramebuffer* vkFramebuffer_array = NULL;

// Fences and Semaphore
VkSemaphore vkSemaphore_backbuffer = (VkSemaphore) VK_NULL_HANDLE;
VkSemaphore vkSemaphore_renderComplete = (VkSemaphore) VK_NULL_HANDLE;

VkFence* vkFence_array = NULL;


// clear color values
VkClearColorValue vkClearColorValue;
 
VkClearDepthStencilValue vkClearDepthStencilValue; 

// Render
BOOL bInitialized = NO;
uint32_t currentImageIndex = UINT32_MAX;

// validation
BOOL bValidation = YES;
uint32_t enabledValidationLayerCount = 0;
const char* enabledValidationLayerName_array[1];	// For VK_LAYER_KHRONOS_VALIDATION

VkDebugReportCallbackEXT vkDebugReportCallbackEXT = (VkDebugReportCallbackEXT) VK_NULL_HANDLE;

PFN_vkDestroyDebugReportCallbackEXT  vkDestroyDebugReportCallbackEXT_fnptr = NULL;

// vertext buffers

typedef struct 
{
	VkBuffer vkBuffer;
	VkDeviceMemory vkDeviceMemory;
	
	
} VertexData;

// Position

VertexData vertexData_position;
VertexData vertexData_texcoord;

// Uniform related declarations
struct MyUniformData
{
	glm::mat4 modelMatrix;
	glm::mat4 viewMatrix;
	glm::mat4 projectionMatrix;
};

struct UniformData
{
	VkBuffer vkBuffer;
	VkDeviceMemory vkDeviceMemory;
};

UniformData uniformData;




// shader related variable
VkShaderModule vkShaderModule_vertex_shader = (VkShaderModule) VK_NULL_HANDLE;
VkShaderModule vkShaderModule_fragment_shader = (VkShaderModule) VK_NULL_HANDLE;

// descriptor set layout
VkDescriptorSetLayout vkDescriptorSetLayout = (VkDescriptorSetLayout) VK_NULL_HANDLE;

// pipeline layout
VkPipelineLayout vkPipelineLayout = (VkPipelineLayout) VK_NULL_HANDLE;

// Descriptor Pool
VkDescriptorPool vkDescriptorPool = (VkDescriptorPool) VK_NULL_HANDLE;


// Descriptor Set
VkDescriptorSet vkDescriptorSet = (VkDescriptorSet) VK_NULL_HANDLE;

// pipeline
VkViewport vkViewport;
VkRect2D vkRect2D_scissor;
VkPipeline vkPipeline = (VkPipeline) VK_NULL_HANDLE;

// texture related global data
VkImage vkImage_Texture = (VkImage) VK_NULL_HANDLE;
VkDeviceMemory vkDeviceMemory_Texture = (VkDeviceMemory) VK_NULL_HANDLE;
VkImageView vkImageView_Texture =(VkImageView) VK_NULL_HANDLE;
VkSampler vkSampler_Texture =(VkSampler) VK_NULL_HANDLE;



// for rotation
float angle = 0.0f;

// forward interface declarations

@interface AppDelegate : NSObject<
NSApplicationDelegate>
@end

@interface View : NSView <NSWindowDelegate>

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
	View *view;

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
	// create View
	view = [[View alloc]initWithFrame:win_rect];
	
	// set above view as content view
	[window setContentView : view];
	
	[window setDelegate : view];
	
	[window makeKeyAndOrderFront : self];
	
	// tell NSApp to activate this window ignoring other window
	
	[NSApp activateIgnoringOtherApps:YES];
	
}

-(void)applicationWillTerminate:(NSNotification*)notification
{
	// code
	
	[self release];
	
	/*if (gpFILE)
	{
		fprintf(gpFILE, "Program Finished Successfully\n");
		fclose(gpFILE);
		gpFILE = NULL;
	}*/

}



-(void)dealloc
{
	// code
	[view release];
	[window release];	
	[super dealloc];
	
}
@end

// implementation of View
@implementation View
{
@private
    CVDisplayLinkRef displayLink; //12May2026_CHANGE_LOG
    NSString *string;
}

-(id)initWithFrame:(NSRect)frame
{
    // code
    self = [super initWithFrame:frame];
    if (self)
    {
        // convert our view into CoreMetalLayered package
        
        [self setWantsLayer:YES];	//12May2026_CHANGE_LOG
        
        // set global view object here -- macOS changes
        
        gpView = (NSView*) self;
        
        int result = [self initialize];
        
        if (result != 0)
        {
            
            fprintf(gpFILE, "initWithFrame() --> initialize() failed\n");
        }
        else
        {
            fprintf(gpFILE, "initWithFrame() --> initialize() succedded\n");
            
        }
        
        // Create displayLink capable of being used by all active display
        
        CVDisplayLinkCreateWithActiveCGDisplays(&displayLink);
        
        // set the display link as our rendering output
        
        CVDisplayLinkSetOutputCallback(displayLink, &displayLinkCallback, self);
        
        // now activate the display link
        
        CVDisplayLinkStart(displayLink);
    }
    return(self);
}

-(void)windowDidBecomeKey:(NSNotification*)notification
{
    // code
    bActiveWindow = YES;
    
}

-(void)windowDidResignKey:(NSNotification*)notification
{
    // code
    
    bActiveWindow = NO;
}

-(NSSize)windowWillResize:(NSWindow*)sender toSize:(NSSize)frameSize
{
    // code
    if (bWindowMinimized == NO)
    {
        CVDisplayLinkStop(displayLink);
        [self resize:frameSize.width :frameSize.height];
    }
    
    return(frameSize);
}

-(void)windowDidResize:(NSNotification*)notification
{
    // code
    
    // start displayLink again
    if (bWindowMinimized == NO)
    {
        CVDisplayLinkStart(displayLink);
        
    }
    
    
}

-(void)windowWillMiniaturize:(NSNotification*)notification
{
    // code
    
    CVDisplayLinkStop(displayLink);
    bWindowMinimized = YES;
    
}

-(void)windowDidMiniaturize:(NSNotification*)notification
{
    
    // code
    
}

-(void)windowDidDeminiaturize:(NSNotification*)notification
{
    
    // code
    
    CVDisplayLinkStart(displayLink);
    bWindowMinimized = NO;
}

-(void)windowWillClose:(NSNotification*)notification
{
    // code
    
    [self uninitialize];
    // change made by me for macos
    //  [NSApp terminate:self];
    
}


-(CVReturn)getFrameForTime : (const CVTimeStamp*)pOutputTime
{
    // code
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc]init];
    
    // call rendering function
    
    [self drawView];
    
    
    
    [pool release];
    
    return (kCVReturnSuccess);
}

-(void)drawRect:(NSRect)dirtyRect
{
    
    // code
    
    // change made by me
    // [self drawView];
    
    
}

-(void)drawView
{
    // code
    
    // display
    [self render];
    
    // update
    [self update];
    
}

// VIMP to have setWantsLayer function successfull which called in initWithFrame(), we must overwrite/implement following two function, 1 for draw and 1 for update

// + indicates static function, - indicates instance function

// for rendering
+(Class)layerClass
{
    // code
    
    return([CAMetalLayer class]);
    
}

// for update
// continously updated layer updated by rendering

-(BOOL)wantsUpdateLayer
{
    // code
    
    return(YES);
    
}

// to have the results setWantsLayer following function is returned resized layer if resizing is done

-(CALayer*)makeBackingLayer
{
    
    // code
    CALayer* layer = [[[self class]layerClass]layer];
    
    CGSize viewSize = [self convertSizeToBacking:CGSizeMake(1.0, 1.0)];
    
    [layer setContentsScale:MIN(viewSize.width, viewSize.height)];
    
    return (layer);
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
            if (bFullScreen == YES)
            {
                [[self window]toggleFullScreen : nil];
                bFullScreen = NO;
            }
            // actual window closing
            [[self window]performClose : self];
            
            break;
            
        case 'F':
        case 'f':
            
            if (bFullScreen == NO)
            {
                [[self window]toggleFullScreen : self];
                bFullScreen = YES;
            }
            else
            {
                
                [[self window ]toggleFullScreen : self];
                bFullScreen = NO;
            }
            
            break;
            
        default:
            break;
    }
    
}

-(void)mouseDown : (NSEvent *)event
{
    string = @"Left Mouse Button is Clicked";
    
    [self setNeedsDisplay : YES];   // this is similar to invalidate rect in windows
}


-(void)rightMouseDown : (NSEvent *)event
{
    string = @"Right Mouse Button is Clicked";
    [self setNeedsDisplay : YES];
}

-(void)dealloc
{
    
    // code
    
    if (displayLink)
    {
        CVDisplayLinkStop(displayLink);
        CVDisplayLinkRelease(displayLink);
        displayLink = NULL;
        
    }
    [super dealloc];
    
}


// user defined methods of view class

-(VkResult) initialize
{
    
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    // code
    vkResult = [self createVulkanInstance];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() - createVulkanInstance() is failed\n");
    }
    else
    {
        fprintf(gpFILE, "initialize() - createVulkanInstance() is succeeded\n");
    }
    
    // create vulkan presentation surface
    vkResult = [self getSupportedSurface];
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() - getSupportedSurface() is failed (%d)\n", vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() - getSupportedSurface() is succeeded\n");
    }
    
    // enumerate and select required physical device and its queue family index
    vkResult = [self getPhysicalDevice];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() - getPhysicalDevice() is failed (%d)\n", vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() - getPhysicalDevice() is succeeded\n");
    }
    
    // printVkInfo step - 3
    
    // print Vulkan info
    vkResult = [self printVkInfo];
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() - printVkInfo() is failed (%d)\n", vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() - printVkInfo() is succeeded\n");
    }
    
    
    
    // vulkan device related
    vkResult = [self createVulkanDevice];
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createVulkanDevice() is failed (%d)\n", vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createVulkanDevice() is succeeded\n");
    }
    
    // device queue
    [self getDeviceQueue];
    
    
    // Swapchain related
    vkResult = [self createSwapchain: VK_FALSE];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createSwapchain() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createSwapchain() is succeeded\n");
    }
    
    
    // create vulkan images and image views
    
    vkResult = [self createImagesAndImageViews];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createImagesAndImageViews() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createImagesAndImageViews() is succeeded\n");
    }
    
    
    // create command pool
    
    vkResult = [self createCommandPool];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createCommandPool() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createCommandPool() is succeeded\n");
    }
    
    // create command buffers
    
    vkResult = [self createCommandBuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createCommandBuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createCommandBuffers() is succeeded\n");
    }
    
    // create vertex buffer
    vkResult = [self createVertexBuffer];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createVertexBuffer() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createVertexBuffer() is succeeded\n");
    }
    
    // texture related
    vkResult = [self createTexture : "Stone.png"];
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "initialize() --> createTexture() is failed for Stone.png (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
        
    {
        fprintf(gpFILE, "initialize() --> createTexture() is succeeded for Stone.png \n");
    }

    
    
    // create uniform buffer
    vkResult = [self createUniformBuffer];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createUniformBuffer() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createUniformBuffer() is succeeded\n");
    }
    
    
    // create shaders
    vkResult = [self createShaders];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createShaders() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createShaders() is succeeded\n");
    }
    
    // descriptor set layout
    
    vkResult = [self createDescriptorSetLayout];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createDescriptorSetLayout() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createDescriptorSetLayout() is succeeded\n");
    }
    
    // pipeline layout
    vkResult = [self createPipelineLayout];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createPipelineLayout() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createPipelineLayout() is succeeded\n");
    }
    
    
    
    // descriptor pool
    vkResult = [self createDescriptorPool];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createDescriptorPool() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createDescriptorPool() is succeeded\n");
    }
    
    fflush(gpFILE);
    
    
    // descriptor Set
    vkResult = [self createDescriptorSet];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createDescriptorSet() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createDescriptorSet() is succeeded\n");
    }
    
    
    
    // RenderPass
    vkResult = [self createRenderPass];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createRenderPass() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createRenderPass() is succeeded\n");
    }
    
    // Pipeline
    vkResult = [self createPipeline];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createPipeline() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createPipeline() is succeeded\n");
    }
    
    
    // Framebuffer
    vkResult = [self createFramebuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createFramebuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createFramebuffers() is succeeded\n");
    }
    
    // semaphore
    
    vkResult = [self createSemaphores];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createSemaphores() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createSemaphores() is succeeded\n");
    }
    
    // Fences
    
    
    vkResult = [self createFences];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> createFences() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> createFences() is succeeded\n");
    }
    
    
    // initialize vkClearColorValue
    
    memset((void*)&vkClearColorValue, 0, sizeof(VkClearColorValue));
    
    vkClearColorValue.float32[0] = 0.0f;
    vkClearColorValue.float32[1] = 0.0f;
    vkClearColorValue.float32[2] = 0.0f;
    vkClearColorValue.float32[3] = 1.0f;		// analogus to glClearColor()
    
    // set default clear depth
    
    memset((void*)&vkClearDepthStencilValue, 0, sizeof(VkClearDepthStencilValue));
    
    vkClearDepthStencilValue.depth = 1.0f;        // float
    
    // set default stencil value
    vkClearDepthStencilValue.stencil = 0;        // uint32_t
    
    vkResult = [self buildCommandBuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "initialize() --> buildCommandBuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "initialize() --> buildCommandBuffers() is succeeded\n");
    }
    
    // initialization is completed
    
    bInitialized = YES;
    
    fprintf(gpFILE, "intialize() --> initialization is completed successfully\n");
    
    return(vkResult);
    
}


-(VkResult)resize:(int)width :(int)height
{
    
    // variable declaration
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    if (height <= 0)
    {
        height = 1;
        
    }
    
    // check the bInitialized variable
    if (bInitialized == NO)
    {
        fprintf(gpFILE, "resize() --> Initialization() yet not completed or failed\n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    
    // as recreation of swapchain is needed we are going to repeat many steps of initialized again hence set bInitialized = NO again.
    
    bInitialized = NO;
    
    // set global winWidth and winHeight variables
    winWidth = width;
    winHeight = height;
    
    // wait for device to complete inhand task
    if (vkDevice)
    {
        vkDeviceWaitIdle(vkDevice);
        fprintf(gpFILE, "resize() --> vkDeviceWaitIdle() is done\n");
    }
    
    // check presence of swapchain
    
    if (vkSwapchainKHR == VK_NULL_HANDLE)
    {
        fprintf(gpFILE, "resize() --> swapchain is already null cannot proceed\n");
        
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    // destroy framebuffer
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkDestroyFramebuffer(vkDevice, vkFramebuffer_array[i], NULL);
        
        
    }
    
    if (vkFramebuffer_array)
    {
        free(vkFramebuffer_array);
        vkFramebuffer_array = NULL;
        
    }
    
    // nikhil
    
    // Destroy old depth image view
    if (vkImageView_depth != VK_NULL_HANDLE)
    {
        vkDestroyImageView(vkDevice, vkImageView_depth, NULL);
        vkImageView_depth = (VkImageView) VK_NULL_HANDLE;

        fprintf(gpFILE, "resize() --> old vkImageView_depth destroyed\n");
    }

    // Destroy old depth image
    if (vkImage_depth != VK_NULL_HANDLE)
    {
        vkDestroyImage(vkDevice, vkImage_depth, NULL);
        vkImage_depth = (VkImage) VK_NULL_HANDLE;

        fprintf(gpFILE, "resize() --> old vkImage_depth destroyed\n");
    }

    // Free old depth image memory
    if (vkDeviceMemory_depth != VK_NULL_HANDLE)
    {
        vkFreeMemory(vkDevice, vkDeviceMemory_depth, NULL);
        vkDeviceMemory_depth = (VkDeviceMemory)VK_NULL_HANDLE;

        fprintf(gpFILE, "resize() --> old vkDeviceMemory_depth freed\n");
    }
    
    
    // nikhil
    
    // destroy command buffer
    
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkFreeCommandBuffers(vkDevice, vkCommandPool, 1, &vkCommandBuffer_array[i]);
        
        
    }
    
    if (vkCommandBuffer_array)
    {
        free(vkCommandBuffer_array);
        vkCommandBuffer_array = NULL;
        
        
    }
    
    
    
    // destroy pipeline
    
    if (vkPipeline)
    {
        vkDestroyPipeline(vkDevice, vkPipeline, NULL);
        vkPipeline = (VkPipeline)VK_NULL_HANDLE;
        
        
    }
    
    // destroy pipeline layout
    
    if (vkPipelineLayout)
    {
        vkDestroyPipelineLayout(vkDevice, vkPipelineLayout, NULL);
        vkPipelineLayout = (VkPipelineLayout)VK_NULL_HANDLE;
        
        
    }
    
    // destroy renderpass
    if (vkRenderPass)
    {
        vkDestroyRenderPass(vkDevice, vkRenderPass, NULL);
        
        
    }
    
    
    // destroy image views
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkDestroyImageView(vkDevice, swapchainImageView_array[i], NULL);
        
    }
    
    
    if (swapchainImageView_array)
    {
        free(swapchainImageView_array);
        swapchainImageView_array = NULL;
        
        
    }
    
    // destroy swapchain images
    
    /*for (uint32_t i = 0; i < swapchainImageCount; i++)
     {
     vkDestroyImage(vkDevice, swapchainImage_array[i], NULL);
     fprintf(gpFILE, "uninitialize() --> vkDestroyImage() is done\n");
     
     fclose(gpFILE);
     
     }*/
    if (swapchainImage_array)
    {
        free(swapchainImage_array);
        swapchainImage_array = NULL;
        
    }
    
    // destroy swapchain
    
    if (vkSwapchainKHR)
    {
        vkDestroySwapchainKHR(vkDevice, vkSwapchainKHR, NULL);
        vkSwapchainKHR = NULL;
        
    }
    
    // recreate for resize
    
    // create swapchain
    
    vkResult = [self createSwapchain: VK_FALSE];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createSwapchain() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    // create vulkan images and image views
    
    vkResult = [self createImagesAndImageViews ];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createImagesAndImageViews() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    
    
    // RenderPass
    vkResult = [self createRenderPass];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createRenderPass() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    // pipeline layout
    vkResult = [self createPipelineLayout];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createPipelineLayout() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    
    
    // Pipeline
    vkResult = [self createPipeline];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createPipeline() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    
    
    // Framebuffer
    vkResult = [self createFramebuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createFramebuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    // create command buffers
    
    vkResult = [self createCommandBuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> createCommandBuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    // buildcommandbuffer
    
    vkResult = [self buildCommandBuffers];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "resize() --> buildCommandBuffers() is failed (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED; 		// why hardcoded resize madhe kalel. vkResult vegla yeta var
        return(vkResult);
    }
    
    bInitialized = YES;
    return(vkResult);
}




-(VkResult) render
{
    
    // variables
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // if control comes here before initialization gets completed return false
    
    if (bInitialized == NO)
    {
        fprintf(gpFILE, "render() --> initialization yet not completed\n");
        
        return((VkResult)VK_FALSE);
        
    }
    
    // acquire index of next swapchain image
    
    PFN_vkAcquireNextImageKHR ObjectiveC_vkAcquireNextImageKHR = NULL;
    
    // 2. Resolve the function pointer after you create your VkDevice
    ObjectiveC_vkAcquireNextImageKHR = (PFN_vkAcquireNextImageKHR)vkGetDeviceProcAddr(vkDevice, "vkAcquireNextImageKHR");
    
    if (!ObjectiveC_vkAcquireNextImageKHR)
    {
        fprintf(gpFILE, "render() --> could not load vkAcquireNextImageKHR() \n");
        vkResult = VK_ERROR_EXTENSION_NOT_PRESENT;
        return(vkResult);
        
    }
    
    vkResult = ObjectiveC_vkAcquireNextImageKHR(vkDevice,
                                                vkSwapchainKHR,
                                                UINT64_MAX,
                                                vkSemaphore_backbuffer,
                                                (VkFence)VK_NULL_HANDLE,
                                                &currentImageIndex);
    
    
    /*vkResult = vkAcquireNextImageKHR(vkDevice,
     vkSwapchainKHR,
     UINT64_MAX,
     vkSemaphore_backbuffer,
     VK_NULL_HANDLE,
     &currentImageIndex);*/
    
    
    // macOs changes
    // if (vkResult != VK_SUCCESS && vkResult != VK_SUBOPTIMAL_KHR && vkResult != VK_ERROR_OUT_OF_DATE_KHR)
    if (vkResult != VK_SUCCESS && vkResult != VK_SUBOPTIMAL_KHR && vkResult == VK_ERROR_OUT_OF_DATE_KHR)
    {
        
        fprintf(gpFILE, "render() --> vkAcquireNextImageKHR() failed\n");
        return(vkResult);
    }
    
    
    // use fence to allow host to wait for completion of execution of previous command buffer
    vkResult = vkWaitForFences(vkDevice, 1, &vkFence_array[currentImageIndex], VK_TRUE, UINT64_MAX);
    
    if (vkResult != VK_SUCCESS)
    {
        fprintf(gpFILE, "render() --> vkWaitForFences() failed\n");
        return(vkResult);
    }
    
    
    // now ready the fences for execution of next command buffer
    
    
    vkResult = vkResetFences(vkDevice, 1, &vkFence_array[currentImageIndex]);
    
    if (vkResult != VK_SUCCESS)
    {
        fprintf(gpFILE, "render() --> vkResetFences() failed\n");
        return(vkResult);
    }
    
    // one of the member of VkSubmitInfo structure requires array of pipeline stages. We have only one of completion of color attachment output. Still we need one member array
    
    const VkPipelineStageFlags waitDstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    
    // Declare, memset, initialize VkSubmitInfoStrucre sructure
    
    VkSubmitInfo vkSubmitInfo;
    
    memset((void*)&vkSubmitInfo, 0, sizeof(VkSubmitInfo));
    
    vkSubmitInfo.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    vkSubmitInfo.pNext = NULL;
    vkSubmitInfo.waitSemaphoreCount = 1;
    vkSubmitInfo.pWaitDstStageMask = &waitDstStageMask;
    vkSubmitInfo.pWaitSemaphores = &vkSemaphore_backbuffer;
    vkSubmitInfo.commandBufferCount = 1;
    vkSubmitInfo.pCommandBuffers = &vkCommandBuffer_array[currentImageIndex];
    vkSubmitInfo.signalSemaphoreCount = 1;
    vkSubmitInfo.pSignalSemaphores = &vkSemaphore_renderComplete;
    
    // now submit work to the queue
    vkResult = vkQueueSubmit(vkQueue, 1, &vkSubmitInfo, vkFence_array[currentImageIndex]);
    
    if (vkResult != VK_SUCCESS)
    {
        fprintf(gpFILE, "render() --> vkQueueSubmit() failed\n");
        return(vkResult);
    }
    
    // we are going to present rendered image after declaring, initializing VkPresentInfoKHR structure
    
    VkPresentInfoKHR vkPresentInfoKHR;
    
    memset((void*)&vkPresentInfoKHR, 0, sizeof(VkPresentInfoKHR));
    
    vkPresentInfoKHR.sType = VK_STRUCTURE_TYPE_PRESENT_INFO_KHR;
    vkPresentInfoKHR.pNext = NULL;
    vkPresentInfoKHR.waitSemaphoreCount = 1;
    vkPresentInfoKHR.pWaitSemaphores = &vkSemaphore_renderComplete;
    vkPresentInfoKHR.swapchainCount = 1;
    vkPresentInfoKHR.pSwapchains = &vkSwapchainKHR;
    vkPresentInfoKHR.pImageIndices = &currentImageIndex;
    
    // now present the queue
    
    vkResult = vkQueuePresentKHR(vkQueue, &vkPresentInfoKHR);
    // macOs changes
    if (vkResult != VK_SUCCESS && vkResult != VK_SUBOPTIMAL_KHR && vkResult != VK_ERROR_OUT_OF_DATE_KHR)
    if (vkResult != VK_SUCCESS && vkResult != VK_SUBOPTIMAL_KHR && vkResult == VK_ERROR_OUT_OF_DATE_KHR)
    {
        
        fprintf(gpFILE, "render() --> vkQueuePresentKHR() failed\n");
        return(vkResult);
    }
    
    
    // macOs changes
    vkDeviceWaitIdle(vkDevice);
    
    vkResult = [self updateUniformBuffer];
    
    if (vkResult != VK_SUCCESS)
    {
        fprintf(gpFILE, "render() --> updateUniformBuffer() failed\n");
        return(vkResult);
    }
    
    
    vkDeviceWaitIdle(vkDevice);
    
    return(vkResult);
}


-(void)update
{
    // code
    angle = angle + 1.0f;
    
    if (angle >= 360.0f)
    {
        angle = angle - 360.0f;
    }
}


-(void)uninitialize
{
    // code
    
    
    // macOS changes
    if (displayLink)
    {
        CVDisplayLinkStop(displayLink);
        CVDisplayLinkRelease(displayLink);
        displayLink = NULL;
    }
    
    // If Application is exitting in full screen
    if (bFullScreen == YES)
    {
        [[self window]toggleFullScreen : nil];
        bFullScreen = NO;
    }
    
    
    
    // idle vulkan device
    
    if (vkDevice)
    {
        vkDeviceWaitIdle(vkDevice);
        fprintf(gpFILE, "uninitialize() --> vkDeviceWaitIdle() is done\n");
    }
    
    
    // Fences
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkDestroyFence(vkDevice, vkFence_array[i], NULL);
        
        
    }
    
    if (vkFence_array)
    {
        free(vkFence_array);
        vkFence_array = NULL;
        
        fprintf(gpFILE, "uninitialize() --> vkFence_array is free\n");
    }
    
    // Semaphores
    if (vkSemaphore_renderComplete)
    {
        vkDestroySemaphore(vkDevice, vkSemaphore_renderComplete, NULL);
        // changes done by me for macos
        //vkSemaphore_renderComplete = NULL;
        vkSemaphore_renderComplete = (VkSemaphore) VK_NULL_HANDLE;;
        
        fprintf(gpFILE, "uninitialize() --> vkSemaphore_renderComplete is free\n");
        
    }
    
    if (vkSemaphore_backbuffer)
    {
        vkDestroySemaphore(vkDevice, vkSemaphore_backbuffer, NULL);
       // changes done by me for macos
        // vkSemaphore_renderComplete = NULL;
        vkSemaphore_backbuffer = (VkSemaphore) VK_NULL_HANDLE;;
        
        fprintf(gpFILE, "uninitialize() --> vkSemaphore_backbuffer is free\n");
        
    }
    
    
    
    // Framebuffer
    
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkDestroyFramebuffer(vkDevice, vkFramebuffer_array[i], NULL);
        
        
    }
    
    if (vkFramebuffer_array)
    {
        free(vkFramebuffer_array);
        vkFramebuffer_array = NULL;
        fprintf(gpFILE, "uninitialize() --> vkFramebuffer_array is free\n");
    }
    
    // nikhil
    
    // Destroy depth image view
    if (vkImageView_depth)
    {
        vkDestroyImageView(vkDevice, vkImageView_depth, NULL);
        vkImageView_depth = (VkImageView)VK_NULL_HANDLE;

        fprintf(gpFILE, "uninitialize() --> vkImageView_depth is free\n");
    }

    // Destroy depth image
    if (vkImage_depth)
    {
        vkDestroyImage(vkDevice, vkImage_depth, NULL);
        vkImage_depth = (VkImage)VK_NULL_HANDLE;

        fprintf(gpFILE, "uninitialize() --> vkImage_depth is free\n");
    }

    // Free depth image memory
    if (vkDeviceMemory_depth)
    {
        vkFreeMemory(vkDevice, vkDeviceMemory_depth, NULL);
        vkDeviceMemory_depth = (VkDeviceMemory)VK_NULL_HANDLE;

        fprintf(gpFILE, "uninitialize() --> vkDeviceMemory_depth is free\n");
    }
    
    // nikhil
    
    // destroy descriptor pool
    // when descriptor pool is destroyed descriptor set created by that pool destroyed automatically
    if (vkDescriptorPool)
    {
        vkDestroyDescriptorPool(vkDevice, vkDescriptorPool, NULL);
        vkDescriptorPool  = (VkDescriptorPool) VK_NULL_HANDLE;
        vkDescriptorSet = (VkDescriptorSet) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkDescriptorPool is free\n");
        fprintf(gpFILE, "uninitialize() --> vkDescriptorSet is free\n");
    }
    
    
    // pipeline layout
    
    if (vkPipelineLayout)
    {
        vkDestroyPipelineLayout(vkDevice, vkPipelineLayout, NULL);
        vkPipelineLayout = (VkPipelineLayout) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkPipelineLayout is free\n");
    }
    
    // descriptor set layout
    
    if (vkDescriptorSetLayout)
    {
        
        vkDestroyDescriptorSetLayout(vkDevice, vkDescriptorSetLayout, NULL);
        vkDescriptorSetLayout = (VkDescriptorSetLayout) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkDescriptorSetLayout is free\n");
    }
    
    
    // pipeline
    
    if (vkPipeline)
    {
        vkDestroyPipeline(vkDevice, vkPipeline, NULL);
        vkPipeline = (VkPipeline)VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkPipeline is free\n");
    }
    
    
    // RenderPass
    if (vkRenderPass)
    {
        vkDestroyRenderPass(vkDevice, vkRenderPass, NULL);
        
        fprintf(gpFILE, "uninitialize() --> vkRenderPass is free\n");
    }
    
    
    
    
    // destroy shader modules
    
    if (vkShaderModule_fragment_shader)
    {
        vkDestroyShaderModule(vkDevice, vkShaderModule_fragment_shader, NULL);
        vkShaderModule_fragment_shader = (VkShaderModule) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkShaderModule_fragment_shader is free\n");
        
    }
    
    if (vkShaderModule_vertex_shader)
    {
        vkDestroyShaderModule(vkDevice, vkShaderModule_vertex_shader, NULL);
        vkShaderModule_vertex_shader = (VkShaderModule)VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkShaderModule_vertex_shader is free\n");
        
    }
    
    // destroy uniform buffer
    
    if (uniformData.vkBuffer)
    {
        vkDestroyBuffer(vkDevice, uniformData.vkBuffer, NULL);
        uniformData.vkBuffer = (VkBuffer) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> uniformData.vkBuffer is free\n");
    }
    
    if (uniformData.vkDeviceMemory)
    {
        vkFreeMemory(vkDevice, uniformData.vkDeviceMemory, NULL);
        uniformData.vkDeviceMemory = (VkDeviceMemory) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> uniformData.vkDeviceMemory is free\n");
        
    }
    
    // texture
    
    if (vkSampler_Texture)
    {
        vkDestroySampler(vkDevice, vkSampler_Texture, NULL);
        
        vkSampler_Texture = (VkSampler) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkSampler_Texture is free\n");
        
        
    }
    
    if (vkImageView_Texture)
    {
        vkDestroyImageView(vkDevice, vkImageView_Texture, NULL);
        
        vkImageView_Texture =(VkImageView) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vkImageView_Texture is free\n");
        
    }
    
    
    if (vkDeviceMemory_Texture)
    {
        vkFreeMemory(vkDevice, vkDeviceMemory_Texture, NULL);
        
        vkDeviceMemory_Texture =(VkDeviceMemory) VK_NULL_HANDLE;
        fprintf(gpFILE, "uninitialize() --> vkDeviceMemory_Texture is free\n");
    
    }
    
    if (vkImage_Texture)
    {
        vkDestroyImage(vkDevice, vkImage_Texture, NULL);
        
        vkImage_Texture =(VkImage) VK_NULL_HANDLE;
        
        
        fprintf(gpFILE, "uninitialize() --> vkImage_Texture is free\n");
    
    }
    
    
    // vertex texcoords buffer

    
    if (vertexData_texcoord.vkDeviceMemory)
    {
        vkFreeMemory(vkDevice, vertexData_texcoord.vkDeviceMemory, NULL);
        
        vertexData_texcoord.vkDeviceMemory = (VkDeviceMemory) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vertexData_texcoord.vkDeviceMemory is free\n");
        
    }
    
    if (vertexData_texcoord.vkBuffer)
    {
        vkDestroyBuffer(vkDevice, vertexData_texcoord.vkBuffer, NULL);
        vertexData_texcoord.vkBuffer =(VkBuffer) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vertexData_texcoord.vkBuffer is free\n");
        
    }
    
    
    
    // vertex buffer
    
    if (vertexData_position.vkDeviceMemory)
    {
        vkFreeMemory(vkDevice, vertexData_position.vkDeviceMemory, NULL);
        
        vertexData_position.vkDeviceMemory = (VkDeviceMemory)VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vertexData_position.vkDeviceMemory is free\n");
        
    }
    
    if (vertexData_position.vkBuffer)
    {
        vkDestroyBuffer(vkDevice, vertexData_position.vkBuffer, NULL);
        vertexData_position.vkBuffer = (VkBuffer) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "uninitialize() --> vertexData_position.vkBuffer is free\n");
        
    }
    
    // command buffer
    
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkFreeCommandBuffers(vkDevice, vkCommandPool, 1, &vkCommandBuffer_array[i]);
        
        fprintf(gpFILE, "uninitialize() --> vkFreeCommandBuffers is done\n");
    }
    
    if (vkCommandBuffer_array)
    {
        free(vkCommandBuffer_array);
        vkCommandBuffer_array = NULL;
        
        fprintf(gpFILE, "uninitialize() --> vkCommandBuffer_array is free\n");
    }
    
    // command pool
    
    if (vkCommandPool)
    {
        vkDestroyCommandPool(vkDevice, vkCommandPool, NULL);
        vkCommandPool = NULL;
        
        fprintf(gpFILE, "uninitialize() --> vkDestroyCommandPool is done\n");
    }
    
    // destroy image views
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkDestroyImageView(vkDevice, swapchainImageView_array[i], NULL);
        fprintf(gpFILE, "uninitialize() --> vkDestroyImageView() is done\n");
    }
    
    
    if (swapchainImageView_array)
    {
        free(swapchainImageView_array);
        swapchainImageView_array = NULL;
        
        fprintf(gpFILE, "uninitialize() --> swapchainImageView_array is free\n");
    }
    
    // free swapchain images
    /*for (uint32_t i = 0; i < swapchainImageCount; i++)
     {
     vkDestroyImage(vkDevice, swapchainImage_array[i], NULL);
     fprintf(gpFILE, "uninitialize() --> vkDestroyImage() is done\n");
     
     fclose(gpFILE);
     
     }*/
    
    if (swapchainImage_array)
    {
        free(swapchainImage_array);
        swapchainImage_array = NULL;
        
        fprintf(gpFILE, "uninitialize() --> swapchainImage_array is free\n");
    }
    
    
    // destroy swapchain
    
    if (vkSwapchainKHR)
    {
        vkDestroySwapchainKHR(vkDevice, vkSwapchainKHR, NULL);
        vkSwapchainKHR = NULL;
        fprintf(gpFILE, "uninitialize() - VkDestroySwapchainKHR() succeeded\n");
    }
    
    // old location of vkDevice destruction
    // destroy vulkan device
    if (vkDevice)
    {
        
        vkDestroyDevice(vkDevice, NULL);
        vkDevice = NULL;
        fprintf(gpFILE, "uninitialize() --> vkDestroyDevice() is done\n");
    }
    
    // No need to destroy/uninitialize device queue
    // No need to destroy selected physical device
    
    // destroy Surface
    if (vkSurfaceKHR)
    {
        vkDestroySurfaceKHR(vkInstance, vkSurfaceKHR, NULL);
        vkSurfaceKHR = (VkSurfaceKHR)VK_NULL_HANDLE;
        fprintf(gpFILE, "uninitialize() - vkDestroySurfaceKHR() succeeded\n");
    }
    
    if (vkDebugReportCallbackEXT && vkDestroyDebugReportCallbackEXT_fnptr)
    {
        vkDestroyDebugReportCallbackEXT_fnptr(vkInstance, vkDebugReportCallbackEXT, NULL);
        
        vkDebugReportCallbackEXT = (VkDebugReportCallbackEXT)VK_NULL_HANDLE;
        
        vkDestroyDebugReportCallbackEXT_fnptr = NULL;
    }
    
    // new location in macOS - changes by Nikhil
    
    
        
    // Steps for instance creation
    // Step 5 - Destroy VkInstance in uninitialize()
    if (vkInstance)
    {
        vkDestroyInstance(vkInstance, NULL);
        vkInstance = (VkInstance) VK_NULL_HANDLE;
        fprintf(gpFILE, "uninitialize() - vkDestroyInstance() succeeded\n");
    }
    
    
    
    // close the log file
    if (gpFILE)
    {
        fprintf(gpFILE, "uninitialize() --> Program terminated Successfully\n");
        fclose(gpFILE);
        
        gpFILE = NULL;
    }
    
    
    
}


/////////////////////////////////////// Definition of Vulkan related functions ///////////////////////////////////

// create instance
-(VkResult) createVulkanInstance
{
    // Steps for instance creation
    
    
    
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // Step 1 - As explained before, fill and initialize required extension names and count in global variables
    vkResult = [self fillInstanceExtensionNames];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVulkanInstance() - fillInstanceExtensionNames() is failed\n");
    }
    else
    {
        fprintf(gpFILE, "createVulkanInstance() - fillInstanceExtensionNames() is succeeded\n");
    }
    
    
    if (bValidation == YES)
    {
        // fill validation layers
        vkResult = [self fillValidationLayerNames];
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createVulkanInstance() - fillValidationLayerNames() is failed\n");
        }
        else
        {
            fprintf(gpFILE, "createVulkanInstance() - fillValidationLayerNames() is succeeded\n");
        }
        
    }
    
    
    
    
    
    // Step 2 - Initialize struct VkApplicationInfo
    VkApplicationInfo vkApplicationInfo;
    memset((void*)&vkApplicationInfo, 0, sizeof(VkApplicationInfo));
    
    
    
    vkApplicationInfo.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO;        // across version generic
    vkApplicationInfo.pNext = NULL;
    vkApplicationInfo.pApplicationName = gpSZAppname;
    vkApplicationInfo.applicationVersion = 1;
    vkApplicationInfo.pEngineName = gpSZAppname;
    vkApplicationInfo.engineVersion = 1;
    vkApplicationInfo.apiVersion = VK_API_VERSION_1_3; // VK_API_VERSION_1_4
    
    // Step 3 - Initialize struct VkInstanceCreateInfo by using information from step 1 and 2
    VkInstanceCreateInfo vkInstanceCreateInfo;
    memset((void*)&vkInstanceCreateInfo, 0, sizeof(VkInstanceCreateInfo));
    
    vkInstanceCreateInfo.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
    vkInstanceCreateInfo.pNext = NULL;
    // mac related changes
    vkInstanceCreateInfo.flags = VK_INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR;
    
    vkInstanceCreateInfo.pApplicationInfo = &vkApplicationInfo;
    vkInstanceCreateInfo.enabledExtensionCount = enableInstanceExtensionCount;
    vkInstanceCreateInfo.ppEnabledExtensionNames = enabledInstanceExtensionNames_array;
    
    if (bValidation == YES)
    {
        vkInstanceCreateInfo.enabledLayerCount = enabledValidationLayerCount;
        vkInstanceCreateInfo.ppEnabledLayerNames = enabledValidationLayerName_array;
    }
    else
    {
        vkInstanceCreateInfo.enabledLayerCount = 0;
        vkInstanceCreateInfo.ppEnabledLayerNames = NULL;
        
    }
    
    // Step 4 - Call vkCreateInstance() to get Vk_Instance in a global variable & do error checking
    vkResult = vkCreateInstance(&vkInstanceCreateInfo, NULL , &vkInstance);
    
    if (vkResult == VK_ERROR_INCOMPATIBLE_DRIVER)
    {
        fprintf(gpFILE, "createVulkanInstance() - vkCreateInstance() failed due to incompatible driver (%d)\n", vkResult);
        return(vkResult);
        
    }
    else if (vkResult == VK_ERROR_EXTENSION_NOT_PRESENT)
    {
        fprintf(gpFILE, "createVulkanInstance() - vkCreateInstance() failed due to required extension not present (%d)\n", vkResult);
        return(vkResult);
    }
    else if (vkResult != VK_SUCCESS)
    {
        fprintf(gpFILE, "createVulkanInstance() - vkCreateInstance() failed due to unknown reason (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createVulkanInstance() - vkCreateInstance() succeeded\n");
    }
    
    // do for validation callbacks
    if (bValidation == YES)
    {
        vkResult = [self createValidationCallbackFunction];
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createVulkanInstance() - createValidationCallbackFunction() is failed\n");
        }
        else
        {
            fprintf(gpFILE, "createVulkanInstance() - createValidationCallbackFunction() is succeeded\n");
        }
    }
    
    
    return(vkResult);
    
    // Step 1 - 4 in intialize()
    
    // Step 5 - Destroy VkInstance in uninitialize()
    
}

// Instance Extension Names
-(VkResult) fillInstanceExtensionNames
{
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    // Instance Extension Steps
    // Step 1 - Find how many instance extensions are supported by Vulkan driver for this version and keep it in a local variable
    uint32_t instanceExtensionCount;
    
    // 1st Vulkan API
    vkResult = vkEnumerateInstanceExtensionProperties(NULL, &instanceExtensionCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillInstanceExtensionNames() - 1st call to vkEnumerateInstanceExtensionProperties() is failed\n");
    }
    else
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() - 1st call to vkEnumerateInstanceExtensionProperties() is succeeded\n");
    }
    
    // Step2 - Allocate and fill struct VkExtensionProperties Array corresponding to above count
    
    VkExtensionProperties* vkExtensionProperties_array = NULL;
    vkExtensionProperties_array = (VkExtensionProperties*)malloc(sizeof(VkExtensionProperties)* instanceExtensionCount);
    // put error checking of malloc here
    vkResult = vkEnumerateInstanceExtensionProperties(NULL, &instanceExtensionCount, vkExtensionProperties_array);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillInstanceExtensionNames() - 2nd call to vkEnumerateInstanceExtensionProperties() is failed\n");
    }
    else
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() - 2nd call to vkEnumerateInstanceExtensionProperties() is succeeded\n");
    }
    
    
    
    // Step 3 - Fill and Display a local string array of extension names obtained from VkExtensionProperties
    char** instanceExtensionNames_array = NULL;
    
    instanceExtensionNames_array = (char**)malloc(sizeof(char*) * instanceExtensionCount );
    
    for (uint32_t i = 0; i < instanceExtensionCount ; i++)
    {
        instanceExtensionNames_array[i] = (char *)malloc(sizeof(char) * strlen(vkExtensionProperties_array[i].extensionName) + 1);
        memcpy(instanceExtensionNames_array[i], vkExtensionProperties_array[i].extensionName, strlen(vkExtensionProperties_array[i].extensionName) + 1);
        fprintf(gpFILE, "fillInstanceExtensionNames() - Vulkan Instance Extension Name = %s\n", instanceExtensionNames_array[i]);
        
    }
    
    
    // Step 4 - As not required here onwards, free VkExtensionProperties array
    free(vkExtensionProperties_array);
    vkExtensionProperties_array = NULL;
    
    
    // Step 5 - Find whether above extension names contain our required two extensions VK_KHR_SURFACE_EXTENSION_NAME and VK_KHR_WIN32_SURFACE_EXTENSION_NAME and Accordingly set two global variables a) required extension count b) required extension names array
    
    VkBool32 vulkanSurfaceExtensionFound = VK_FALSE;
    
    VkBool32 metalSurfaceExtensionFound = VK_FALSE;
    
    // mac changes
    VkBool32 vulkanPortabilityEnumerationExtensionFound = VK_FALSE;        // 1.3.216.0 version pasun suru zala
    
    VkBool32 debugReportExtensionFound = VK_FALSE;
    
    for (uint32_t i = 0; i < instanceExtensionCount; i++)
    {
        if (strcmp(instanceExtensionNames_array[i], VK_KHR_SURFACE_EXTENSION_NAME) == 0)
        {
            vulkanSurfaceExtensionFound = VK_TRUE;
            enabledInstanceExtensionNames_array[enableInstanceExtensionCount++] = VK_KHR_SURFACE_EXTENSION_NAME;
        }
        // macOS changes
        // VK_MVK_MACOS_SURFACE_EXTENSION_NAME
        if (strcmp(instanceExtensionNames_array[i], VK_EXT_METAL_SURFACE_EXTENSION_NAME) == 0)
        {
            metalSurfaceExtensionFound = VK_TRUE;
            enabledInstanceExtensionNames_array[enableInstanceExtensionCount++] = VK_EXT_METAL_SURFACE_EXTENSION_NAME;
            
        }
        
        // mac changes
        // VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME
        if (strcmp(instanceExtensionNames_array[i], VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME) == 0)
        {
            vulkanPortabilityEnumerationExtensionFound = VK_TRUE;
            enabledInstanceExtensionNames_array[enableInstanceExtensionCount++] = VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME;
            
        }
        
        
        if (strcmp(instanceExtensionNames_array[i], VK_EXT_DEBUG_REPORT_EXTENSION_NAME) == 0)
        {
            debugReportExtensionFound = VK_TRUE;
            
            if (bValidation == YES)
            {
                enabledInstanceExtensionNames_array[enableInstanceExtensionCount++] = VK_EXT_DEBUG_REPORT_EXTENSION_NAME;
            }
            else
            {
                // array will not have entry of VK_EXT_DEBUG_REPORT_EXTENSION_NAME
                
            }
        }
    }
    
    // Step 6 - As not needed henceforth, free local string array
    for (uint32_t i = 0; i < instanceExtensionCount; i++)
    {
        free(instanceExtensionNames_array[i]);
        
    }
    
    free(instanceExtensionNames_array);
    
    // Step 7 - Print whether our vulkan driver supports our required extension names or not
    if (vulkanSurfaceExtensionFound == VK_FALSE)
    {
        // we have to return vkResult from function hence this option
        vkResult = VK_ERROR_INITIALIZATION_FAILED; // returned hardcoded failure
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_KHR_SURFACE_EXTENSION_NAME not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_KHR_SURFACE_EXTENSION_NAME extension found\n");
    }
    
    if (metalSurfaceExtensionFound == VK_FALSE)
    {
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_EXT_METAL_SURFACE_EXTENSION_NAME not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_EXT_METAL_SURFACE_EXTENSION_NAME extension found\n");
    }
    
    
    if (vulkanPortabilityEnumerationExtensionFound == VK_FALSE)
    {
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() - VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME extension found\n");
    }
    
    if (debugReportExtensionFound == VK_FALSE)
    {
        if (bValidation == YES)
        {
            vkResult = VK_ERROR_INITIALIZATION_FAILED;
            fprintf(gpFILE, "fillInstanceExtensionNames() --> Validation is ON and required  VK_EXT_DEBUG_REPORT_EXTENSION_NAME not supported\n");
            
            return(vkResult);
        }
        else
        {
            fprintf(gpFILE, "fillInstanceExtensionNames() --> Validation is OFF and VK_EXT_DEBUG_REPORT_EXTENSION_NAME is  supported ");
        }
        
        
    }
    else
    {
        if (bValidation == YES)
        {
            
            fprintf(gpFILE, "fillInstanceExtensionNames() --> Validation is ON and required  VK_EXT_DEBUG_REPORT_EXTENSION_NAME is supported\n");
            
            
        }
        else
        {
            
            fprintf(gpFILE, "fillInstanceExtensionNames() --> Validation is OFF and VK_EXT_DEBUG_REPORT_EXTENSION_NAME is not supported ");
            
        }
        
        
    }
    
    
    // Step 8 - Print Only supported extension names
    for (uint32_t i = 0; i < enableInstanceExtensionCount; i++)
    {
        fprintf(gpFILE, "fillInstanceExtensionNames() = enabled vulkan extension name = %s\n", enabledInstanceExtensionNames_array[i]);
    }
    
    return(vkResult);
    
    
    
}

-(VkResult) fillValidationLayerNames
{
    
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    uint32_t validationLayerCount = 0;
    
    // code
    vkResult = vkEnumerateInstanceLayerProperties(&validationLayerCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillValidationLayerNames() --> 1st call to vkEnumerateInstanceLayerProperties() is failed %d \n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillValidationLayerNames() --> 1st call to vkEnumerateInstanceLayerProperties() is succeeded\n");
    }
    
    
    VkLayerProperties* vkLayerProperties_array = NULL;
    
    vkLayerProperties_array = (VkLayerProperties*)malloc(sizeof(VkLayerProperties) * validationLayerCount);
    
    vkResult = vkEnumerateInstanceLayerProperties(&validationLayerCount, vkLayerProperties_array);
    
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillValidationLayerNames() --> 2nd call to vkEnumerateInstanceLayerProperties() is failed %d\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillValidationLayerNames() --> 2nd call to vkEnumerateInstanceLayerProperties() is succeeded\n");
    }
    
    char** validationLayerNames_array = NULL;
    
    validationLayerNames_array = (char**)malloc(sizeof(char*) * validationLayerCount);
    
    for (uint32_t i = 0; i < validationLayerCount; i++)
    {
        validationLayerNames_array[i] = (char*)malloc(sizeof(char) * strlen(vkLayerProperties_array[i].layerName)+1);
        
        memcpy(validationLayerNames_array[i], vkLayerProperties_array[i].layerName, strlen(vkLayerProperties_array[i].layerName)+1);
        
        fprintf(gpFILE,"fillValidationLayerNames() --> Vulkan Validation Layer Name = %s\n", validationLayerNames_array[i]);
        
    }
    
    free(vkLayerProperties_array);
    vkLayerProperties_array = NULL;
    
    // for required validation layer
    
    VkBool32 validationLayerFound = VK_FALSE;
    
    for (uint32_t i = 0; i < validationLayerCount; i++)
    {
        if (strcmp(validationLayerNames_array[i], "VK_LAYER_KHRONOS_validation" ) == 0)
        {
            validationLayerFound = VK_TRUE;
            
            enabledValidationLayerName_array[enabledValidationLayerCount++] = "VK_LAYER_KHRONOS_validation";
            
        }
        
    }
    
    for(uint32_t i = 0; i < validationLayerCount; i++)
    {
        free(validationLayerNames_array[i]);
        
    }
    
    free(validationLayerNames_array);
    
    
    
    if (validationLayerFound == VK_FALSE)
    {
        
        if (bValidation == VK_FALSE)
            
            vkResult = VK_ERROR_INITIALIZATION_FAILED; // returned hardcoded failure
        fprintf(gpFILE, "fillValidationLayerNames() - VK_LAYER_KHRONOS_validation not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillValidationLayerNames() - VK_LAYER_KHRONOS_validation extension found\n");
    }
    
    for (uint32_t i = 0; i < enabledValidationLayerCount; i++)
    {
        fprintf(gpFILE, "fillValidationLayerNames() = enabled vulkan validation layer name = %s\n", enabledValidationLayerName_array[i]);
        
    }
    
    
    
    return(vkResult);
}

-(VkResult) createValidationCallbackFunction
{
    // call back function
    
    PFN_vkCreateDebugReportCallbackEXT vkCreateDebugReportCallbackEXT_fnptr;
    
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    
    
    // code
    // get the required function pointers
    vkCreateDebugReportCallbackEXT_fnptr = (PFN_vkCreateDebugReportCallbackEXT)vkGetInstanceProcAddr(vkInstance, "vkCreateDebugReportCallbackEXT");
    
    if (vkCreateDebugReportCallbackEXT_fnptr == NULL)
    {
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkGetInstanceProcAddr() failed to get function pointer for vkCreateDebugReportCallbackEXT()\n");
        
        return(vkResult);
        
    }
    else
    {
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkGetInstanceProcAddr() succedded to get function pointer for vkCreateDebugReportCallbackEXT()\n");
        
    }
    
    
    vkDestroyDebugReportCallbackEXT_fnptr = (PFN_vkDestroyDebugReportCallbackEXT)vkGetInstanceProcAddr(vkInstance, "vkDestroyDebugReportCallbackEXT");
    
    if (vkDestroyDebugReportCallbackEXT_fnptr == NULL)
    {
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkGetInstanceProcAddr() failed to get function pointer for vkDestroyDebugReportCallbackEXT()\n");
        
        return(vkResult);
        
    }
    else
    {
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkGetInstanceProcAddr() succedded to get function pointer for vkDestroyDebugReportCallbackEXT()\n");
        
    }
    
    // get the vulkan debug report call back object
    
    VkDebugReportCallbackCreateInfoEXT vkDebugReportCallbackCreateInfoEXT;
    
    memset((void*)&vkDebugReportCallbackCreateInfoEXT, 0, sizeof(VkDebugReportCallbackCreateInfoEXT));
    
    vkDebugReportCallbackCreateInfoEXT.sType = VK_STRUCTURE_TYPE_DEBUG_REPORT_CALLBACK_CREATE_INFO_EXT;
    vkDebugReportCallbackCreateInfoEXT.pNext = NULL;
    vkDebugReportCallbackCreateInfoEXT.flags = VK_DEBUG_REPORT_ERROR_BIT_EXT | VK_DEBUG_REPORT_WARNING_BIT_EXT;
    vkDebugReportCallbackCreateInfoEXT.pfnCallback = debugReportCallback;
    vkDebugReportCallbackCreateInfoEXT.pUserData = NULL;
    
    vkResult = vkCreateDebugReportCallbackEXT_fnptr(vkInstance, &vkDebugReportCallbackCreateInfoEXT, NULL, &vkDebugReportCallbackEXT);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkCreateDebugReportCallbackEXT_fnptr() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createValidationCallbackFunction() --> vkCreateDebugReportCallbackEXT_fnptr() is succeeded\n");
    }
    
    
    
    return(vkResult);
}


// get supported surface
-(VkResult) getSupportedSurface
{
    // local variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    // Step 2
   VkMetalSurfaceCreateInfoEXT vkMetalSurfaceCreateInfoEXT;
    memset((void*)&vkMetalSurfaceCreateInfoEXT, 0, sizeof(VkMetalSurfaceCreateInfoEXT));
    
    vkMetalSurfaceCreateInfoEXT.sType = VK_STRUCTURE_TYPE_METAL_SURFACE_CREATE_INFO_EXT;
    vkMetalSurfaceCreateInfoEXT.pNext = NULL;
    vkMetalSurfaceCreateInfoEXT.flags = 0;
    vkMetalSurfaceCreateInfoEXT.pLayer = (CAMetalLayer*)[gpView layer];
    
    vkResult = vkCreateMetalSurfaceEXT(vkInstance, &vkMetalSurfaceCreateInfoEXT, NULL, &vkSurfaceKHR);
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getSupportedSurface() - vkCreateMetalSurfaceEXT() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getSupportedSurface() - vkCreateMetalSurfaceEXT() is succeeded\n");
    }
    
    
    return(vkResult);
    
}

// get physical device
-(VkResult) getPhysicalDevice
{
    // local variable
    VkResult vkResult = VK_SUCCESS;
    
    
    // code
    // step - 2
    vkResult = vkEnumeratePhysicalDevices(vkInstance, &physicalDeviceCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDevice() - 1st call to vkEnumeratePhysicalDevices() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else if (physicalDeviceCount == 0)
    {
        
        fprintf(gpFILE, "getPhysicalDevice() - vkEnumeratePhysicalDevices() resulted zero devices \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevice() - 1st call to vkEnumeratePhysicalDevices() is succeeded\n");
    }
    
    // step - 3
    
    vkPhysicalDevice_array = (VkPhysicalDevice*)malloc(sizeof(VkPhysicalDevice) * physicalDeviceCount);
    
    // step - 4
    vkResult = vkEnumeratePhysicalDevices(vkInstance, &physicalDeviceCount, vkPhysicalDevice_array);
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDevice() - 2nd call to vkEnumeratePhysicalDevices() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevice() - 2nd call to vkEnumeratePhysicalDevices() is succeeded\n");
    }
    
    // step - 5
    
    VkBool32 bFound = VK_FALSE;
    // step - 5 - 1
    
    for (uint32_t i = 0; i < physicalDeviceCount; i++)
    {
        uint32_t queueCount = UINT32_MAX;
        
        vkGetPhysicalDeviceQueueFamilyProperties(vkPhysicalDevice_array[i], &queueCount, NULL);
        
        // if physical device is present, it must support atleast one queue. Hence queueCount validation not required.
        
        VkQueueFamilyProperties* vkQueueFamilyProperties_array = NULL;
        vkQueueFamilyProperties_array = (VkQueueFamilyProperties*)malloc(sizeof(VkQueueFamilyProperties)*queueCount);
        
        vkGetPhysicalDeviceQueueFamilyProperties(vkPhysicalDevice_array[i], &queueCount, vkQueueFamilyProperties_array);
        
        VkBool32* isQueueSurfaceSupported_array = NULL;
        
        isQueueSurfaceSupported_array = (VkBool32*)malloc(sizeof(VkBool32) * queueCount);
        
        for (uint32_t j = 0; j < queueCount; j++)
        {
            vkGetPhysicalDeviceSurfaceSupportKHR(vkPhysicalDevice_array[i],j,vkSurfaceKHR, &isQueueSurfaceSupported_array[j]);
            
        }
        
        for (uint32_t j = 0; j < queueCount; j++)
        {
            if (vkQueueFamilyProperties_array[j].queueFlags & VK_QUEUE_GRAPHICS_BIT)
            {
                if (isQueueSurfaceSupported_array[j] == VK_TRUE)
                {
                    vkPhysicalDevice_selected = vkPhysicalDevice_array[i];
                    graphicsQueueFamilyIndex_selected = j;
                    bFound = VK_TRUE;
                }
            }
        }
        
        if (isQueueSurfaceSupported_array)
        {
            free(isQueueSurfaceSupported_array);
            isQueueSurfaceSupported_array = NULL;
            fprintf(gpFILE, "getPhysicalDevice() - succedded to free isQueueSurfaceSupported_array\n");
        }
        
        if (vkQueueFamilyProperties_array)
        {
            free(vkQueueFamilyProperties_array);
            vkQueueFamilyProperties_array = NULL;
            fprintf(gpFILE, "getPhysicalDevice() - succedded to free vkQueueFamilyProperties_array\n");
        }
        
        if (bFound == VK_TRUE)
        {
            break;
        }
        
    }
    
    if (bFound == VK_TRUE)
    {
        fprintf(gpFILE, "getPhysicalDevice() - is succedded to select required physical device with graphics enable\n");
        
        
        
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevice() - is failed to obtain graphics supported physical device\n");
        
        if (vkPhysicalDevice_array)
        {
            free(vkPhysicalDevice_array);
            vkPhysicalDevice_array = NULL;
            fprintf(gpFILE, "getPhysicalDevice() - succedded to free vkPhysicalDevice_array\n");
            
        }
        
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    memset((void*)&vkPhysicalDeviceMemoryProperties, 0, sizeof(VkPhysicalDeviceMemoryProperties));
    
    vkGetPhysicalDeviceMemoryProperties(vkPhysicalDevice_selected,&vkPhysicalDeviceMemoryProperties);
    
    VkPhysicalDeviceFeatures vkPhysicalFeatures;
    memset((void*)&vkPhysicalFeatures, 0, sizeof(VkPhysicalDeviceFeatures));
    vkGetPhysicalDeviceFeatures(vkPhysicalDevice_selected, &vkPhysicalFeatures);
    
    if (vkPhysicalFeatures.tessellationShader)
    {
        fprintf(gpFILE, "getPhysicalDevice() - selected PhysicalFeatures supports tessellationShader \n");
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevice() - selected PhysicalFeatures not supports tessellationShader \n");
    }
    
    if (vkPhysicalFeatures.geometryShader)
    {
        fprintf(gpFILE, "getPhysicalDevice() - selected PhysicalFeatures supports geometryShader \n");
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevice() - selected PhysicalFeatures not supports geometryShader \n");
    }
    
    return(vkResult);
}

// print vulkan info
-(VkResult) printVkInfo
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    fprintf(gpFILE, "*************************** Vulkan Information Start *************************\n");
    
    for (uint32_t i = 0; i < physicalDeviceCount ; i++)
    {
        VkPhysicalDeviceProperties vkPhysicalDeviceProperties;
        memset((void*)&vkPhysicalDeviceProperties, 0, sizeof(VkPhysicalDeviceProperties));
        
        vkGetPhysicalDeviceProperties(vkPhysicalDevice_array[i], &vkPhysicalDeviceProperties);
        
        uint32_t majorVersion = VK_API_VERSION_MAJOR(vkPhysicalDeviceProperties.apiVersion);
        uint32_t minorVersion = VK_API_VERSION_MINOR(vkPhysicalDeviceProperties.apiVersion);
        uint32_t patchVersion = VK_API_VERSION_PATCH(vkPhysicalDeviceProperties.apiVersion);
        
        // API Version
        fprintf(gpFILE, "API Version = %d.%d.%d\n", majorVersion, minorVersion, patchVersion);
        
        // Device Name
        fprintf(gpFILE, "Device Name = %s\n", vkPhysicalDeviceProperties.deviceName);
        
        // Device type
        switch(vkPhysicalDeviceProperties.deviceType)
        {
            case VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU:
                fprintf(gpFILE, "Device Type = Integrated GPU (iGPU)\n");
                break;
                
            case VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU:
                
                fprintf(gpFILE, "Device Type = Discrete GPU (dGPU)\n");
                break;
                
            case VK_PHYSICAL_DEVICE_TYPE_VIRTUAL_GPU:
                
                fprintf(gpFILE, "Device Type = Virtual GPU (vGPU)\n");
                break;
                
            case VK_PHYSICAL_DEVICE_TYPE_CPU:
                
                fprintf(gpFILE, "Device Type = CPU \n");
                break;
                
                
            case VK_PHYSICAL_DEVICE_TYPE_OTHER:
                
                fprintf(gpFILE, "Device Type = OTHER \n");
                break;
                
            default:
                fprintf(gpFILE, "Device Type = UNKNOWN\n");
                break;
                
        }
        
        // Vendor ID
        fprintf(gpFILE, "Vendor ID = 0x%04x\n",vkPhysicalDeviceProperties.vendorID);
        
        // Device ID
        fprintf(gpFILE, "Device ID = 0x%04x\n",vkPhysicalDeviceProperties.deviceID);
        
    }
    
    // free global physical device array
    
    if (vkPhysicalDevice_array)
    {
        free(vkPhysicalDevice_array);
        vkPhysicalDevice_array = NULL;
        fprintf(gpFILE, "printVkInfo() - succedded to free vkPhysicalDevice_array\n");
        
    }
    
    fprintf(gpFILE, "*************************** Vulkan Information End *************************\n");
    
    return(vkResult);
}


// device extension names
-(VkResult) fillDeviceExtensionNames
{
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    // Device Extension Steps
    // Step 1 - Find how many Device extensions are supported by Vulkan driver for this version and keep it in a local variable
    uint32_t deviceExtensionCount;
    
    // 1st Vulkan API
    vkResult = vkEnumerateDeviceExtensionProperties(vkPhysicalDevice_selected, NULL, &deviceExtensionCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillDeviceExtensionNames() - 1st call to vkEnumerateDeviceExtensionProperties() is failed\n");
        
    }
    else
    {
        fprintf(gpFILE, "fillDeviceExtensionNames() - 1st call to vkEnumerateDeviceExtensionProperties() is succeeded\n");
        fprintf(gpFILE,"fillDeviceExtensionNames() - device count = %d\n", deviceExtensionCount);
    }
    
    // Step2 - Allocate and fill struct VkExtensionProperties Array corresponding to above count
    
    VkExtensionProperties* vkExtensionProperties_array = NULL;
    vkExtensionProperties_array = (VkExtensionProperties*)malloc(sizeof(VkExtensionProperties)* deviceExtensionCount);
    // put error checking of malloc here
    vkResult = vkEnumerateDeviceExtensionProperties(vkPhysicalDevice_selected, NULL, &deviceExtensionCount, vkExtensionProperties_array);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "fillDeviceExtensionNames() - 2nd call to vkEnumerateDeviceExtensionProperties() is failed\n");
    }
    else
    {
        fprintf(gpFILE, "fillDeviceExtensionNames() - 2nd call to vkEnumerateDeviceExtensionProperties() is succeeded\n");
    }
    
    
    
    // Step 3 - Fill and Display a local string array of extension names obtained from VkExtensionProperties
    char** deviceExtensionNames_array = NULL;
    
    deviceExtensionNames_array = (char**)malloc(sizeof(char*) * deviceExtensionCount );
    
    for (uint32_t i = 0; i < deviceExtensionCount ; i++)
    {
        deviceExtensionNames_array[i] = (char *)malloc(sizeof(char) * strlen(vkExtensionProperties_array[i].extensionName) + 1);
        memcpy(deviceExtensionNames_array[i], vkExtensionProperties_array[i].extensionName, strlen(vkExtensionProperties_array[i].extensionName) + 1);
        fprintf(gpFILE, "fillDeviceExtensionNames() - Vulkan Device Extension Name = %s\n", deviceExtensionNames_array[i]);
        
    }
    
    
    
    // Step 4 - As not required here onwards, free VkExtensionProperties array
    free(vkExtensionProperties_array);
    vkExtensionProperties_array = NULL;
    
    
    // Step 5 - Find whether above extension names contain our required two extensions VK_KHR_SWAPCHAIN_EXTENSION_NAME  and Accordingly set two global variables a) required extension count b) required extension names array
    
    
    VkBool32 vulkanSwapchainExtensionFound = VK_FALSE;
    
    // macOs changes
    VkBool32 vulkanPortabilitySubsetExtensionFound = VK_FALSE;
    
    
    for (uint32_t i = 0; i < deviceExtensionCount; i++)
    {
        if (strcmp(deviceExtensionNames_array[i], VK_KHR_SWAPCHAIN_EXTENSION_NAME) == 0)
        {
            
            vulkanSwapchainExtensionFound = VK_TRUE;
            enabledDeviceExtensionNames_array[enableDeviceExtensionCount++] = VK_KHR_SWAPCHAIN_EXTENSION_NAME;
        }
        
        // VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME
        if (strcmp(deviceExtensionNames_array[i], VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME) == 0)
        {
            
            vulkanPortabilitySubsetExtensionFound = VK_TRUE;
            enabledDeviceExtensionNames_array[enableDeviceExtensionCount++] = VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME;
        }
        
    }
    
    
    
    // Step 6 - As not needed henceforth, free local string array
    for (uint32_t i = 0; i < deviceExtensionCount; i++)
    {
        free(deviceExtensionNames_array[i]);
        
    }
    
    free(deviceExtensionNames_array);
    
    
    
    // Step 7 - Print whether our vulkan driver supports our required extension names or not
    if (vulkanSwapchainExtensionFound == VK_FALSE)
    {
        // we have to return vkResult from function hence this option
        vkResult = VK_ERROR_INITIALIZATION_FAILED; // returned hardcoded failure
        fprintf(gpFILE, "fillDeviceExtensionNames() - VK_KHR_SWAPCHAIN_EXTENSION_NAME not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillDeviceExtensionNames() - VK_KHR_SWAPCHAIN_EXTENSION_NAME extension found\n");
    }
    
    if (vulkanPortabilitySubsetExtensionFound == VK_FALSE)
    {
        // we have to return vkResult from function hence this option
        vkResult = VK_ERROR_INITIALIZATION_FAILED; // returned hardcoded failure
        fprintf(gpFILE, "fillDeviceExtensionNames() - VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME not found\n");
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "fillDeviceExtensionNames() - VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME extension found\n");
    }
    
    
    
    // Step 8 - Print Only supported extension names
    for (uint32_t i = 0; i < enableDeviceExtensionCount; i++)
    {
        fprintf(gpFILE, "fillDeviceExtensionNames() = enabled vulkan extension name = %s\n", enabledDeviceExtensionNames_array[i]);
    }
    
    
    return(vkResult);
    
    
    
}

// vulkan device related
-(VkResult) createVulkanDevice
{
    // function declaration
    
    
    // variable declaration
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // device extension names
    vkResult = [self fillDeviceExtensionNames];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVulkanDevice() --> fillDeviceExtensionNames() is failed (%d)\n", vkResult);
    }
    else
    {
        fprintf(gpFILE, "createVulkanDevice() --> fillDeviceExtensionNames() is succeeded\n");
    }
    
    // newly added code
    float queuePriorities [1] = {1.0f};
    
    VkDeviceQueueCreateInfo vkDeviceQueueCreateInfo;
    
    memset((void*)&vkDeviceQueueCreateInfo, 0, sizeof(VkDeviceQueueCreateInfo));
    
    
    vkDeviceQueueCreateInfo.sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO;
    vkDeviceQueueCreateInfo.pNext = NULL;
    vkDeviceQueueCreateInfo.flags = 0;
    vkDeviceQueueCreateInfo.queueFamilyIndex = graphicsQueueFamilyIndex_selected;
    vkDeviceQueueCreateInfo.queueCount = 1;
    //vkDeviceQueueCreateInfo.pQueuePriorities = NULL; // Nvidia
    vkDeviceQueueCreateInfo.pQueuePriorities = queuePriorities; // Intel UHD and Nvidia
    
    // initialize VkDeviceCreateInfo structure
    VkDeviceCreateInfo vkDeviceCreateInfo;
    memset((void*)&vkDeviceCreateInfo, 0, sizeof(VkDeviceCreateInfo));
    
    vkDeviceCreateInfo.sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO;
    
    vkDeviceCreateInfo.pNext = NULL;
    vkDeviceCreateInfo.flags = 0;
    
    vkDeviceCreateInfo.enabledExtensionCount = enableDeviceExtensionCount;
    vkDeviceCreateInfo.ppEnabledExtensionNames = enabledDeviceExtensionNames_array;
    vkDeviceCreateInfo.enabledLayerCount = 0;
    vkDeviceCreateInfo.ppEnabledLayerNames = NULL;
    vkDeviceCreateInfo.pEnabledFeatures = NULL;
    
    vkDeviceCreateInfo.queueCreateInfoCount = 1;
    vkDeviceCreateInfo.pQueueCreateInfos = &vkDeviceQueueCreateInfo;
    
    
    vkResult = vkCreateDevice(vkPhysicalDevice_selected, &vkDeviceCreateInfo, NULL, &vkDevice);
    
    
    
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVulkanDevice() --> vkCreateDevice() is failed (%d)\n", vkResult);
        
    }
    else
    {
        fprintf(gpFILE, "createVulkanDevice() --> vkCreateDevice() is succeeded\n");
    }
    
    return(vkResult);
    
}

-(void) getDeviceQueue
{
    
    // code
    
    vkGetDeviceQueue(vkDevice, graphicsQueueFamilyIndex_selected, 0, &vkQueue);
    
    if (vkQueue == VK_NULL_HANDLE)
    {
        fprintf(gpFILE, "getDeviceQueue() --> vkGetDeviceQueue() returned NULL\n");
        return;
    }
    else
    {
        fprintf(gpFILE, "getDeviceQueue() --> vkGetDeviceQueue() succedded\n");
    }
    
}

-(VkResult) getPhysicalDeviceSurfaceFormatAndColorSpace
{
    // variable declaration
    VkResult vkResult = VK_SUCCESS;
    uint32_t formatCount = 0;
    
    // code
    // get the count of supported color formats
    
    vkResult = vkGetPhysicalDeviceSurfaceFormatsKHR(vkPhysicalDevice_selected, vkSurfaceKHR, &formatCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> 1st call to vkGetPhysicalDeviceSurfaceFormatsKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else if (formatCount == 0)
    {
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> vkGetPhysicalDeviceSurfaceFormatsKHR() resulted zero color formats (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> 1st call to vkGetPhysicalDeviceSurfaceFormatsKHR() is succeeded\n");
    }
    
    // declare and allocate vkSurfaceFormatKHR array
    VkSurfaceFormatKHR *vkSurfaceFormatKHR_array = (VkSurfaceFormatKHR*)malloc(formatCount*sizeof(VkSurfaceFormatKHR));
    
    // filling the array
    vkResult = vkGetPhysicalDeviceSurfaceFormatsKHR(vkPhysicalDevice_selected, vkSurfaceKHR, &formatCount, vkSurfaceFormatKHR_array);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> 2nd call to vkGetPhysicalDeviceSurfaceFormatsKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> 2nd call to vkGetPhysicalDeviceSurfaceFormatsKHR() is succeeded\n");
    }
    
    // decide surface color format 1st
    if ((formatCount == 1) && (vkSurfaceFormatKHR_array[0].format == VK_FORMAT_UNDEFINED))
    {
        vkFormat_color = VK_FORMAT_B8G8R8A8_UNORM;
    }
    else
    {
        vkFormat_color = vkSurfaceFormatKHR_array[0].format;
    }
    
    // decide surface color space
    vkColorSpaceKHR = vkSurfaceFormatKHR_array[0].colorSpace;
    
    if (vkSurfaceFormatKHR_array)
    {
        free(vkSurfaceFormatKHR_array);
        vkSurfaceFormatKHR_array = NULL;
        fprintf(gpFILE, "getPhysicalDeviceSurfaceFormatAndColorSpace() --> vkSurfaceFormatKHR_array free succedded\n");
        
        
    }
    
    return(vkResult);
    
}

-(VkResult) getPhysicalDevicePresentMode
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    uint32_t presentModeCount = 0;
    
    // code
    
    // get the count of presentModeCount
    vkResult = vkGetPhysicalDeviceSurfacePresentModesKHR(vkPhysicalDevice_selected, vkSurfaceKHR, &presentModeCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> 1st call to vkGetPhysicalDevicePresentModesKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else if (presentModeCount == 0)
    {
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> vkGetPhysicalDevicePresentModesKHR() resulted zero color formats (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> 1st call to vkGetPhysicalDevicePresentModesKHR() is succeeded\n");
    }
    
    // declare and allocate vkPresentModeKHR_array
    VkPresentModeKHR *vkPresentModeKHR_array = (VkPresentModeKHR *)malloc(presentModeCount * sizeof(VkPresentModeKHR));
    
    // filling the array
    vkResult = vkGetPhysicalDeviceSurfacePresentModesKHR(vkPhysicalDevice_selected, vkSurfaceKHR, &presentModeCount, vkPresentModeKHR_array);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> 2nd call to vkGetPhysicalDevicePresentModesKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> 2nd call to vkGetPhysicalDevicePresentModesKHR() is succeeded\n");
    }
    
    // decide presentation mode
    
    for(uint32_t i = 0; i < presentModeCount; i++)
    {
        if (vkPresentModeKHR_array[i] == VK_PRESENT_MODE_MAILBOX_KHR)
        {
            vkPresentModeKHR = VK_PRESENT_MODE_MAILBOX_KHR;
            break;
        }
        
    }
    
    if (vkPresentModeKHR != VK_PRESENT_MODE_MAILBOX_KHR)
    {
        vkPresentModeKHR = VK_PRESENT_MODE_FIFO_KHR;
        
    }
    
    fprintf(gpFILE, "getPhysicalDevicePresentMode() --> vkPresentModeKHR = %d\n", vkPresentModeKHR);
    
    
    if (vkPresentModeKHR_array)
    {
        free(vkPresentModeKHR_array);
        vkPresentModeKHR_array = NULL;
        fprintf(gpFILE, "getPhysicalDevicePresentMode() --> vkPresentModeKHR_array free succedded\n");
        
        
    }
    
    return(vkResult);
    
}

// Swapchain related

-(VkResult) createSwapchain:(VkBool32) vsync
{
    // function declaration
    
    
    // variable declaration
    VkResult vkResult = VK_SUCCESS;
    
    
    // code
    
    // color format and color space - step 1
    vkResult = [self getPhysicalDeviceSurfaceFormatAndColorSpace];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSwapchain() --> getPhysicalDeviceSurfaceFormatAndColorSpace() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createSwapchain() --> getPhysicalDeviceSurfaceFormatAndColorSpace() is succeeded\n");
    }
    
    // step 2 get physical device surface capabilities
    VkSurfaceCapabilitiesKHR vkSurfaceCapabilitiesKHR;
    memset((void*)&vkSurfaceCapabilitiesKHR, 0, sizeof(VkSurfaceCapabilitiesKHR));
    
    vkResult = vkGetPhysicalDeviceSurfaceCapabilitiesKHR(vkPhysicalDevice_selected, vkSurfaceKHR, &vkSurfaceCapabilitiesKHR);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSwapchain() --> vkGetPhysicalDeviceSurfaceCapabilitiesKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createSwapchain() --> vkGetPhysicalDeviceSurfaceCapabilitiesKHR() is succeeded\n");
    }
    
    
    // step 3 - findout desired swapchain image count
    uint32_t testingNoOfSwapchainImages = vkSurfaceCapabilitiesKHR.minImageCount + 1;
    uint32_t desiredNoOfSwapchainImages = 0;
    
    
    if (vkSurfaceCapabilitiesKHR.maxImageCount > 0 && vkSurfaceCapabilitiesKHR.maxImageCount < testingNoOfSwapchainImages)
    {
        desiredNoOfSwapchainImages = vkSurfaceCapabilitiesKHR.maxImageCount;
    }
    else
    {
        desiredNoOfSwapchainImages = vkSurfaceCapabilitiesKHR.minImageCount;
    }
    
    // step 4 - decide image width and height of swapchain
    
    memset((void*)&vkExtent2D_Swapchain, 0, sizeof(VkExtent2D));
    
    if (vkSurfaceCapabilitiesKHR.currentExtent.width != UINT32_MAX)
    {
        vkExtent2D_Swapchain.width = vkSurfaceCapabilitiesKHR.currentExtent.width;
        vkExtent2D_Swapchain.height = vkSurfaceCapabilitiesKHR.currentExtent.height;
        
        fprintf(gpFILE, "createSwapchain() --> (if block) Swapchain image width X height = %d X %d\n", vkExtent2D_Swapchain.width, vkExtent2D_Swapchain.height);
    }
    else
    {
        // if surface size is already defined then swapchain image size must match with it
        VkExtent2D vkExtent2D;
        memset((void*)&vkExtent2D, 0, sizeof(VkExtent2D));
        
        vkExtent2D.width = (uint32_t)winWidth;
        vkExtent2D.height = (uint32_t)winHeight;
        
        vkExtent2D_Swapchain.width = MAX(vkSurfaceCapabilitiesKHR.minImageExtent.width, MIN(vkSurfaceCapabilitiesKHR.maxImageExtent.width,vkExtent2D.width));
        vkExtent2D_Swapchain.height = MAX(vkSurfaceCapabilitiesKHR.minImageExtent.height, MIN(vkSurfaceCapabilitiesKHR.maxImageExtent.height,vkExtent2D.height));
        
        
        fprintf(gpFILE, "createSwapchain() -->  (else block) Swapchain image width X height = %d X %d\n", vkExtent2D_Swapchain.width, vkExtent2D_Swapchain.height);
    }
    
    // step 5 - set swapchain image usage flag
    VkImageUsageFlags vkImageUsageFlags = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT;     // enum
    
    // step 6 - whether to conside pre-transform/flipping or not;
    VkSurfaceTransformFlagBitsKHR vkSurfaceTransformFlagBitsKHR;      // enum
    
    if (vkSurfaceCapabilitiesKHR.supportedTransforms & VK_SURFACE_TRANSFORM_IDENTITY_BIT_KHR)
    {
        vkSurfaceTransformFlagBitsKHR = VK_SURFACE_TRANSFORM_IDENTITY_BIT_KHR;
    }
    else
    {
        vkSurfaceTransformFlagBitsKHR = vkSurfaceCapabilitiesKHR.currentTransform;
    }
    
    
    // Presentation Mode - step 7
    vkResult = [self getPhysicalDevicePresentMode];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSwapchain() --> getPhysicalDevicePresentMode() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createSwapchain() --> getPhysicalDevicePresentMode() is succeeded\n");
    }
    
    // step 8 - initialize structure VkSwapchainCreateInfo
    VkSwapchainCreateInfoKHR vkSwapchainCreateInfoKHR;
    
    memset((void*)&vkSwapchainCreateInfoKHR, 0, sizeof(VkSwapchainCreateInfoKHR));
    
    vkSwapchainCreateInfoKHR.sType = VK_STRUCTURE_TYPE_SWAPCHAIN_CREATE_INFO_KHR;
    vkSwapchainCreateInfoKHR.pNext = NULL;
    vkSwapchainCreateInfoKHR.flags = 0;
    vkSwapchainCreateInfoKHR.surface = vkSurfaceKHR;
    vkSwapchainCreateInfoKHR.minImageCount = desiredNoOfSwapchainImages;
    vkSwapchainCreateInfoKHR.imageFormat = vkFormat_color;
    vkSwapchainCreateInfoKHR.imageColorSpace = vkColorSpaceKHR;
    vkSwapchainCreateInfoKHR.imageExtent.width = vkExtent2D_Swapchain.width;
    vkSwapchainCreateInfoKHR.imageExtent.height = vkExtent2D_Swapchain.height;
    vkSwapchainCreateInfoKHR.imageUsage = vkImageUsageFlags;
    vkSwapchainCreateInfoKHR.preTransform = vkSurfaceTransformFlagBitsKHR;
    vkSwapchainCreateInfoKHR.imageArrayLayers = 1;
    vkSwapchainCreateInfoKHR.imageSharingMode = VK_SHARING_MODE_EXCLUSIVE;
    vkSwapchainCreateInfoKHR.compositeAlpha = VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR;
    vkSwapchainCreateInfoKHR.presentMode = vkPresentModeKHR;
    vkSwapchainCreateInfoKHR.clipped = VK_TRUE;
    
    // step 9 - create swapchain
    vkResult = vkCreateSwapchainKHR(vkDevice, &vkSwapchainCreateInfoKHR, NULL, &vkSwapchainKHR);
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSwapchain() --> vkCreateSwapchainKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createSwapchain() --> vkCreateSwapchainKHR() is succeeded\n");
    }
    
    
    
    return(vkResult);
}


// Swapchain images and image views

-(VkResult) createImagesAndImageViews
{
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    
    
    // code
    // get swapchain image count
    vkResult = vkGetSwapchainImagesKHR(vkDevice, vkSwapchainKHR, &swapchainImageCount, NULL);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> 1st call to vkGetSwapchainImagesKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else if (swapchainImageCount == 0)
    {
        fprintf(gpFILE, "createImagesAndImageViews() --> vkGetSwapchainImagesKHR() resulted zero swapchain images (%d)\n", vkResult);
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> 1st call to vkGetSwapchainImagesKHR() is succeeded\n");
        fprintf(gpFILE, "createImagesAndImageViews() --> gives swapchain image count is %d\n", swapchainImageCount);
    }
    
    // Allocate swapchain image array
    
    swapchainImage_array = (VkImage*)malloc(sizeof(VkImage) * swapchainImageCount);
    
    // fill the swapchain image array by swapchain images
    vkResult = vkGetSwapchainImagesKHR(vkDevice, vkSwapchainKHR, &swapchainImageCount, swapchainImage_array);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> 2nd call to vkGetSwapchainImagesKHR() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> 2nd call to vkGetSwapchainImagesKHR() is succeeded\n");
        
    }
    
    // Allocate swapchain image views
    
    swapchainImageView_array = (VkImageView*)malloc(sizeof(VkImageView) * swapchainImageCount);
    
    // initialize VkImageViewCreateInfo structure
    VkImageViewCreateInfo vkImageViewCreateInfo;
    
    memset((void*)&vkImageViewCreateInfo, 0, sizeof(VkImageViewCreateInfo));
    
    vkImageViewCreateInfo.sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO;
    vkImageViewCreateInfo.pNext = NULL;
    vkImageViewCreateInfo.flags = 0;
    vkImageViewCreateInfo.format = vkFormat_color;
    vkImageViewCreateInfo.components.r = VK_COMPONENT_SWIZZLE_R;
    vkImageViewCreateInfo.components.g = VK_COMPONENT_SWIZZLE_G;
    vkImageViewCreateInfo.components.b = VK_COMPONENT_SWIZZLE_B;
    vkImageViewCreateInfo.components.a = VK_COMPONENT_SWIZZLE_A;
    
    // Image - resource, Image View - sub resource. subResource Image madhlach asta
    vkImageViewCreateInfo.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    vkImageViewCreateInfo.subresourceRange.baseMipLevel = 0;
    vkImageViewCreateInfo.subresourceRange.levelCount = 1;
    vkImageViewCreateInfo.subresourceRange.baseArrayLayer = 0;
    vkImageViewCreateInfo.subresourceRange.layerCount = 1;
    vkImageViewCreateInfo.viewType = VK_IMAGE_VIEW_TYPE_2D;
    
    
    // now fill image view array using above structure
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkImageViewCreateInfo.image = swapchainImage_array[i];
        
        
        vkResult = vkCreateImageView(vkDevice, &vkImageViewCreateInfo, NULL, &swapchainImageView_array[i]);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createImagesAndImageViews() --> vkCreateImageViews() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "createImagesAndImageViews() --> vkCreateImageViews() is succeeded for iteration (%d)\n", i);
            
        }
        
    }
    
    // for depth image
    vkResult = [self getSupportedDepthFormat];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  getSupportedDepthFormat() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  getSupportedDepthFormat() is succeeded\n");
        
    }
    
    // format depth image initialize VkImageCreateInfo()
    VkImageCreateInfo vkImageCreateInfo;
    
    memset((void*)&vkImageCreateInfo, 0, sizeof(VkImageCreateInfo));
    
    vkImageCreateInfo.sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO;
    vkImageCreateInfo.pNext = NULL;
    vkImageCreateInfo.flags = 0;
    vkImageCreateInfo.imageType = VK_IMAGE_TYPE_2D;
    vkImageCreateInfo.format = vkFormat_depth;
    vkImageCreateInfo.extent.width = vkExtent2D_Swapchain.width;
    vkImageCreateInfo.extent.height = vkExtent2D_Swapchain.height;
    vkImageCreateInfo.extent.depth = 1;
    vkImageCreateInfo.mipLevels = 1;
    vkImageCreateInfo.arrayLayers = 1;
    vkImageCreateInfo.samples = VK_SAMPLE_COUNT_1_BIT;
    vkImageCreateInfo.tiling = VK_IMAGE_TILING_OPTIMAL;
    vkImageCreateInfo.usage = VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT;
    
    vkResult = vkCreateImage(vkDevice, &vkImageCreateInfo, NULL, &vkImage_depth);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkCreateImage() is failed for depth (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkCreateImage() is succeeded for depth\n");
        
    }
    
    
    // memory requirements for depth image
    VkMemoryRequirements vkMemoryRequirements;
    
    memset((void*)&vkMemoryRequirements, 0, sizeof(VkMemoryRequirements));
    
    vkGetImageMemoryRequirements(vkDevice, vkImage_depth, &vkMemoryRequirements);
    
    VkMemoryAllocateInfo vkMemoryAllocateInfo;
    
    memset((void*)&vkMemoryAllocateInfo, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo.pNext = NULL;
    vkMemoryAllocateInfo.allocationSize = vkMemoryRequirements.size;
    vkMemoryAllocateInfo.memoryTypeIndex = 0;
    
    // macOS changes
    VkBool32 foundMatchingMemoryType_Depth = VK_FALSE;
    
    
    
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements.memoryTypeBits & 1) == 1)
        {
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT)
            {
                vkMemoryAllocateInfo.memoryTypeIndex = i;
                // macOS changes
                foundMatchingMemoryType_Depth = VK_TRUE;
                break;
            }
        }
        
        vkMemoryRequirements.memoryTypeBits >>= 1;
        
    }
    
    // macOS changes
    if (foundMatchingMemoryType_Depth == VK_FALSE)
    {
        vkResult = VK_ERROR_OUT_OF_DEVICE_MEMORY;
        fprintf(gpFILE, "createImagesAndImageViews() --> No Matching device local memory found\n");
                return(vkResult);
        
    }
    
    
    
    
    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo, NULL, &vkDeviceMemory_depth);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkAllocateMemory() is failed  for depth(%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkAllocateMemory() is succeeded  for depth\n");
        
    }
    
    
    vkResult = vkBindImageMemory(vkDevice, vkImage_depth, vkDeviceMemory_depth, 0);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkBindBufferMemory() is failed  for depth(%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() -->  vkBindBufferMemory() is succeeded  for depth\n");
        
    }
    
    // create image view for above depth image
    
    memset((void*)&vkImageViewCreateInfo, 0, sizeof(VkImageViewCreateInfo));
    
    vkImageViewCreateInfo.sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO;
    vkImageViewCreateInfo.pNext = NULL;
    vkImageViewCreateInfo.flags = 0;
    vkImageViewCreateInfo.format = vkFormat_depth;
    
    // Image - resource, Image View - sub resource. subResource Image madhlach asta
    vkImageViewCreateInfo.subresourceRange.aspectMask = VK_IMAGE_ASPECT_DEPTH_BIT ;
    
    // macOS changes
    if (vkFormat_depth == VK_FORMAT_D32_SFLOAT_S8_UINT
        || vkFormat_depth == VK_FORMAT_D24_UNORM_S8_UINT
        || vkFormat_depth == VK_FORMAT_D16_UNORM_S8_UINT)
    {
        vkImageViewCreateInfo.subresourceRange.aspectMask = vkImageViewCreateInfo.subresourceRange.aspectMask | VK_IMAGE_ASPECT_STENCIL_BIT;
        
    }
    vkImageViewCreateInfo.subresourceRange.baseMipLevel = 0;
    vkImageViewCreateInfo.subresourceRange.levelCount = 1;
    vkImageViewCreateInfo.subresourceRange.baseArrayLayer = 0;
    vkImageViewCreateInfo.subresourceRange.layerCount = 1;
    vkImageViewCreateInfo.viewType = VK_IMAGE_VIEW_TYPE_2D;
    vkImageViewCreateInfo.image = vkImage_depth;
    
    vkResult = vkCreateImageView(vkDevice, &vkImageViewCreateInfo, NULL, &vkImageView_depth);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> vkCreateImageViews() is failed for depth (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createImagesAndImageViews() --> vkCreateImageViews() is succeeded for depth \n");
        
    }
    
    
    
    return(vkResult);
}

// depth related
-(VkResult) getSupportedDepthFormat
{
    VkResult vkResult = VK_SUCCESS;
    
    
    
    // code
    
    VkFormat vkFormat_depth_array [] = {VK_FORMAT_D32_SFLOAT_S8_UINT,
        VK_FORMAT_D32_SFLOAT,
        VK_FORMAT_D24_UNORM_S8_UINT,
        VK_FORMAT_D16_UNORM_S8_UINT,
        VK_FORMAT_D16_UNORM
    };
    
    for (uint32_t i = 0; i < sizeof(vkFormat_depth_array)/sizeof(vkFormat_depth_array[0]); i++)
    {
        VkFormatProperties vkFormatProperties;
        
        memset((void*)&vkFormatProperties, 0, sizeof(VkFormatProperties));
        
        vkGetPhysicalDeviceFormatProperties(vkPhysicalDevice_selected, vkFormat_depth_array[i], &vkFormatProperties);
        
        if (vkFormatProperties.optimalTilingFeatures & VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT)
        {
            
            vkFormat_depth = vkFormat_depth_array[i];
            vkResult = VK_SUCCESS;
            break;
        }
        
    }
    
    return(vkResult);
}

// command pull
-(VkResult) createCommandPool
{
    
    // variable declaration
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    VkCommandPoolCreateInfo vkCommandPoolCreateInfo;
    
    memset((void*)&vkCommandPoolCreateInfo, 0, sizeof(VkCommandPoolCreateInfo));
    
    vkCommandPoolCreateInfo.sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO;
    vkCommandPoolCreateInfo.pNext = NULL;
    vkCommandPoolCreateInfo.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    vkCommandPoolCreateInfo.queueFamilyIndex = graphicsQueueFamilyIndex_selected;
    
    vkResult = vkCreateCommandPool(vkDevice, &vkCommandPoolCreateInfo, NULL, &vkCommandPool);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createCommandPool() -->  vkCreateCommandPool() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createCommandPool() -->  vkCreateCommandPool() is succeeded\n");
        
    }
    
    return(vkResult);
    
}

// command buffers
-(VkResult) createCommandBuffers
{
    // variable declarations
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // initialize VkCommandBufferAllocateInfo
    
    VkCommandBufferAllocateInfo vkCommandBufferAllocateInfo;
    
    memset((void*)&vkCommandBufferAllocateInfo, 0, sizeof(VkCommandBufferAllocateInfo));
    
    vkCommandBufferAllocateInfo.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
    vkCommandBufferAllocateInfo.pNext = NULL ;
    //vkCommandBufferAllocateInfo.flags = 0;
    vkCommandBufferAllocateInfo.commandPool = vkCommandPool;
    vkCommandBufferAllocateInfo.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    vkCommandBufferAllocateInfo.commandBufferCount = 1;
    
    // allocate global buffer
    vkCommandBuffer_array = (VkCommandBuffer*)malloc(sizeof(VkCommandBuffer) * swapchainImageCount);
    
    // allocate command buffers
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkResult = vkAllocateCommandBuffers(vkDevice, &vkCommandBufferAllocateInfo, &vkCommandBuffer_array[i]);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createCommandBuffers() -->  vkAllocateCommandBuffers() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "createCommandBuffers() -->  vkAllocateCommandBuffers() is succeeded for iteration (%d)\n", i);
            
        }
        
    }
    
    
    return(vkResult);
    
    
}


// create vertex buffer
-(VkResult) createVertexBuffer
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    float pyramidPosition[] =
{
     // front
     0.0f,  1.0f,  0.0f, // front-top
    -1.0f, -1.0f,  1.0f, // front-left
     1.0f, -1.0f,  1.0f, // front-right
     
     // right
     0.0f,  1.0f,  0.0f, // right-top
     1.0f, -1.0f,  1.0f, // right-left
     1.0f, -1.0f, -1.0f, // right-right

     // back
     0.0f,  1.0f,  0.0f, // back-top
     1.0f, -1.0f, -1.0f, // back-left
    -1.0f, -1.0f, -1.0f, // back-right

     // left
     0.0f,  1.0f,  0.0f, // left-top
    -1.0f, -1.0f, -1.0f, // left-left
    -1.0f, -1.0f,  1.0f, // left-right
};

    // texcoords
    float pyramidTexcoords[] =
    {
        // front
        0.5, 1.0, // front-top
        0.0, 0.0, // front-left
        1.0, 0.0, // front-right

        // right
        0.5, 1.0, // right-top
        1.0, 0.0, // right-left
        0.0, 0.0, // right-right

        // back
        0.5, 1.0, // back-top
        0.0, 0.0, // back-left
        1.0, 0.0, // back-right

        // left
        0.5, 1.0, // left-top
        1.0, 0.0, // left-left
        0.0, 0.0, // left-right
    };

    
    memset((void*)&vertexData_position, 0, sizeof(VertexData));
    
    VkBufferCreateInfo vkBufferCreateInfo;
    
    memset((void*)&vkBufferCreateInfo, 0, sizeof(VkBufferCreateInfo));
    
    vkBufferCreateInfo.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO;
    vkBufferCreateInfo.pNext = NULL;
    vkBufferCreateInfo.flags = 0;    // valid flags are used in scattered buffers
    vkBufferCreateInfo.size = sizeof(pyramidPosition);
    vkBufferCreateInfo.usage = VK_BUFFER_USAGE_VERTEX_BUFFER_BIT;
    
    
    vkResult = vkCreateBuffer(vkDevice, &vkBufferCreateInfo, NULL, &vertexData_position.vkBuffer);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkCreateBuffer() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkCreateBuffer() is succeeded \n");
        
    }
    
    VkMemoryRequirements vkMemoryRequirements;
    
    memset((void*)&vkMemoryRequirements, 0, sizeof(VkMemoryRequirements));
    
    vkGetBufferMemoryRequirements(vkDevice, vertexData_position.vkBuffer, &vkMemoryRequirements);
    
    VkMemoryAllocateInfo vkMemoryAllocateInfo;
    
    memset((void*)&vkMemoryAllocateInfo, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo.pNext = NULL;
    vkMemoryAllocateInfo.allocationSize = vkMemoryRequirements.size;
    vkMemoryAllocateInfo.memoryTypeIndex = 0;
    
    
    // macOS changes
    VkBool32 foundMatchingMemoryType_Vertex = VK_FALSE;
    
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements.memoryTypeBits & 1) == 1)
        {
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT)
            {
                vkMemoryAllocateInfo.memoryTypeIndex = i;
                foundMatchingMemoryType_Vertex = VK_TRUE;
                break;
            }
        }
        
        vkMemoryRequirements.memoryTypeBits >>= 1;
        
    }
    
    // macOS changes
    if (foundMatchingMemoryType_Vertex == VK_FALSE)
    {
        vkResult = VK_ERROR_OUT_OF_DEVICE_MEMORY;
        fprintf(gpFILE, "createVertexBuffer() --> No Matching vertex local memory found\n");
                return(vkResult);
        
    }
    
    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo, NULL, &vertexData_position.vkDeviceMemory);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkAllocateMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkAllocateMemory() is succeeded \n");
        
    }
    
    
    vkResult = vkBindBufferMemory(vkDevice, vertexData_position.vkBuffer, vertexData_position.vkDeviceMemory, 0);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkBindBufferMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkBindBufferMemory() is succeeded \n");
        
    }
    
    void* data = NULL;
    
    vkResult = vkMapMemory(vkDevice,
                           vertexData_position.vkDeviceMemory,
                           0,    // offset 0th offset pasun map kar
                           vkMemoryAllocateInfo.allocationSize,    // end of memory, kuthparyant
                           0,    // reseved must be zero
                           &data // output yetana bharun yenar
                           );
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkMapMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkMapMemory() is succeeded \n");
        
    }
    
    // actual memory mapped
    memcpy(data,                 // target
           pyramidPosition,    // source
           sizeof(pyramidPosition)    // sizeof data
           );
    
    // unmap
    vkUnmapMemory(vkDevice, vertexData_position.vkDeviceMemory);
    
    // vertex texcoords buffer
    
    foundMatchingMemoryType_Vertex = VK_FALSE;
    memset((void*)&vertexData_texcoord, 0, sizeof(VertexData));
    
    
    
    memset((void*)&vkBufferCreateInfo, 0, sizeof(VkBufferCreateInfo));
    
    vkBufferCreateInfo.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO;
    vkBufferCreateInfo.pNext = NULL;
    vkBufferCreateInfo.flags = 0;    // valid flags are used in scattered buffers
    vkBufferCreateInfo.size = sizeof(pyramidTexcoords);
    vkBufferCreateInfo.usage = VK_BUFFER_USAGE_VERTEX_BUFFER_BIT;
    
    
    vkResult = vkCreateBuffer(vkDevice, &vkBufferCreateInfo, NULL, &vertexData_texcoord.vkBuffer);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createVertexBuffer() -->  vkCreateBuffer() is failed for vertex texcoords buffer (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkCreateBuffer() is succeeded for vertex texcoords buffer \n");
        
    }
        
    
    
    memset((void*)&vkMemoryRequirements, 0, sizeof(VkMemoryRequirements));
    
    vkGetBufferMemoryRequirements(vkDevice, vertexData_texcoord.vkBuffer, &vkMemoryRequirements);
    
    
    
    memset((void*)&vkMemoryAllocateInfo, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo.pNext = NULL;
    vkMemoryAllocateInfo.allocationSize = vkMemoryRequirements.size;
    vkMemoryAllocateInfo.memoryTypeIndex = 0;
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements.memoryTypeBits & 1) == 1)
        {
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT)
            {
                vkMemoryAllocateInfo.memoryTypeIndex = i;
                foundMatchingMemoryType_Vertex = VK_TRUE;
                break;
            }
        }
        
        vkMemoryRequirements.memoryTypeBits >>= 1;
        
    }
    
    // macOS changes
    if (foundMatchingMemoryType_Vertex == VK_FALSE)
    {
        vkResult = VK_ERROR_OUT_OF_DEVICE_MEMORY;
        fprintf(gpFILE, "createVertexBuffer() --> No Matching vertex local memory found\n");
                return(vkResult);
        
    }
    
    
    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo, NULL, &vertexData_texcoord.vkDeviceMemory);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createVertexBuffer() -->  vkAllocateMemory() is failed for vertex texcoords buffer (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkAllocateMemory() is succeeded for vertex texcoords buffer \n");
        
    }
    
    
    vkResult = vkBindBufferMemory(vkDevice, vertexData_texcoord.vkBuffer, vertexData_texcoord.vkDeviceMemory, 0);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createVertexBuffer() -->  vkBindBufferMemory() is failed for vertex texcoords buffer (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkBindBufferMemory() is succeeded for vertex texcoords buffer \n");
        
    }
    
    data = NULL;
    
    vkResult = vkMapMemory(vkDevice,
                            vertexData_texcoord.vkDeviceMemory,
                            0,    // offset 0th offset pasun map kar
                            vkMemoryAllocateInfo.allocationSize,    // end of memory, kuthparyant
                            0,    // reseved must be zero
                            &data // output yetana bharun yenar
                            );
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createVertexBuffer() -->  vkMapMemory() is failed for vertex texcoords buffer (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createVertexBuffer() -->  vkMapMemory() is succeeded for vertex texcoords buffer \n");
        
    }
    
    // actual memory mapped
    memcpy(data,                 // target
            pyramidTexcoords,    // source
            sizeof(pyramidTexcoords)    // sizeof data
            );
            
    // unmap
    vkUnmapMemory(vkDevice, vertexData_texcoord.vkDeviceMemory);
    
    
    
    return(vkResult);
    
}


// texture related

-(VkResult) createTexture:(const char*)textureFileName
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // step 1 - get image data
    
    NSBundle* appBundle = [NSBundle mainBundle];
    
    NSString* appDirName = [appBundle bundlePath];
    NSString* parentDirPath = [appDirName stringByDeletingLastPathComponent];
    
    const char* szFileName = textureFileName;
    
    NSString* shaderFileNameWithPath = [NSString stringWithFormat:@"%@/%s", parentDirPath,szFileName];
    
    const char* pszShaderFileNameWithPath = [shaderFileNameWithPath cStringUsingEncoding:NSASCIIStringEncoding];
    
    
    
    FILE* fp = NULL;
    
    fp = fopen(pszShaderFileNameWithPath, "rb");        // read binary
    
    if (fp == NULL)
    {
        fprintf(gpFILE, "fopen() failed to open the textureFileName\n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    uint8_t* image_data = NULL;        // byte or short - unsigned int
    
    int texture_width, texture_height, texture_channels;
    
    image_data = stbi_load_from_file(
                        fp,
                        &texture_width,
                        &texture_height,
                        &texture_channels, STBI_rgb_alpha);      // stbi - i form image
    
    if ((image_data == NULL) || (texture_width <= 0) || (texture_height <= 0) || (texture_channels <= 0))
    {
        fprintf(gpFILE, "createTexture() --> stbi_load_from_file() failed to get the image info \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    VkDeviceSize image_size = texture_width * texture_height * 4; // 4 for RGBA    // VkDeviceSize internally uint64_t
    
    // step 2 Put above image to staging buffer
    
    VkBuffer vkBuffer_stagingBuffer = (VkBuffer) VK_NULL_HANDLE;
    
    VkDeviceMemory vkDeviceMemory_stagingBuffer = (VkDeviceMemory) VK_NULL_HANDLE;
    
    VkBufferCreateInfo vkBufferCreateInfo_stagingBuffer;
    
    memset((void*)&vkBufferCreateInfo_stagingBuffer, 0, sizeof(VkBufferCreateInfo));
    
    vkBufferCreateInfo_stagingBuffer.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO;
    vkBufferCreateInfo_stagingBuffer.pNext = NULL;
    vkBufferCreateInfo_stagingBuffer.flags = 0;
    vkBufferCreateInfo_stagingBuffer.size = image_size;
    vkBufferCreateInfo_stagingBuffer.usage = VK_BUFFER_USAGE_TRANSFER_SRC_BIT; // this data is our source mhnun src

    vkBufferCreateInfo_stagingBuffer.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
    
    vkResult = vkCreateBuffer(vkDevice, &vkBufferCreateInfo_stagingBuffer, NULL, &vkBuffer_stagingBuffer);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkCreateBuffer() for staging buffer is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkCreateBuffer() for staging buffer is succeeded \n");
        
    }
    
    VkMemoryRequirements vkMemoryRequirements_stagingBuffer;
    memset((void*)&vkMemoryRequirements_stagingBuffer, 0, sizeof(VkMemoryRequirements));
    
    vkGetBufferMemoryRequirements(vkDevice, vkBuffer_stagingBuffer, &vkMemoryRequirements_stagingBuffer);
    
    VkMemoryAllocateInfo vkMemoryAllocateInfo_stagingBuffer;
    
    memset((void*)&vkMemoryAllocateInfo_stagingBuffer, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo_stagingBuffer.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo_stagingBuffer.pNext = NULL;
    vkMemoryAllocateInfo_stagingBuffer.allocationSize = vkMemoryRequirements_stagingBuffer.size;
    vkMemoryAllocateInfo_stagingBuffer.memoryTypeIndex = 0;
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements_stagingBuffer.memoryTypeBits & 1) == 1)
        {
            
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & (VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT))    // check texture
            {
                vkMemoryAllocateInfo_stagingBuffer.memoryTypeIndex = i;
                break;
            }
        }

        vkMemoryRequirements_stagingBuffer.memoryTypeBits >>= 1;
        
    }
    
    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo_stagingBuffer, NULL, &vkDeviceMemory_stagingBuffer);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkAllocateMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkAllocateMemory() is succeeded \n");
        
    }
    
    vkResult = vkBindBufferMemory(vkDevice, vkBuffer_stagingBuffer, vkDeviceMemory_stagingBuffer, 0);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkBindBufferMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkBindBufferMemory() is succeeded \n");
        
    }

    void* data = NULL;
    
    vkResult = vkMapMemory(vkDevice,
                            vkDeviceMemory_stagingBuffer,
                            0,
                            image_size,
                            0,
                            &data
                            );
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkMapMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkMapMemory() is succeeded \n");
        
    }
    
    memcpy(data,         // target
            image_data,    // source
            image_size    // sizeof data
            );
    
    vkUnmapMemory(vkDevice, vkDeviceMemory_stagingBuffer);
    
    // as copying of image data is already done using staging buffer, we can free actual image data given by stb
    
    stbi_image_free(image_data);
    
    image_data = NULL;
    
    fprintf(gpFILE, "createTexture() --> freeing of image_data is done \n");
    
    // step 3 create "Device only visible", empty but enough sized vkImage
    
    VkImageCreateInfo vkImageCreateInfo;
    memset((void*)&vkImageCreateInfo, 0, sizeof(VkImageCreateInfo));
    
    vkImageCreateInfo.sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO;
    vkImageCreateInfo.pNext = NULL;
    vkImageCreateInfo.flags = 0;
    vkImageCreateInfo.imageType = VK_IMAGE_TYPE_2D;

    vkImageCreateInfo.format = VK_FORMAT_R8G8B8A8_UNORM;    // kahi samples madhe SRGB sapdel, we have portability between mobile.
    vkImageCreateInfo.extent.width = texture_width;
    vkImageCreateInfo.extent.height = texture_height;
    vkImageCreateInfo.extent.depth = 1;
    vkImageCreateInfo.mipLevels = 1;
    vkImageCreateInfo.arrayLayers = 1;
    vkImageCreateInfo.samples = VK_SAMPLE_COUNT_1_BIT;
    vkImageCreateInfo.tiling = VK_IMAGE_TILING_OPTIMAL;
    vkImageCreateInfo.usage = VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_SAMPLED_BIT;        // DST - Destination, Sample bit = sampler sathi
    vkImageCreateInfo.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
    vkImageCreateInfo.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    
    vkResult = vkCreateImage(vkDevice, &vkImageCreateInfo, NULL, &vkImage_Texture);
    
    
    

    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkCreateImage() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkCreateImage() is succeeded \n");
        
    }
    
    VkMemoryRequirements vkMemoryRequirements_image;
    
    memset((void*)&vkMemoryRequirements_image, 0, sizeof(VkMemoryRequirements));
    
    vkGetImageMemoryRequirements(vkDevice, vkImage_Texture, &vkMemoryRequirements_image);
    
    VkMemoryAllocateInfo vkMemoryAllocateInfo_image;
    
    memset((void*)&vkMemoryAllocateInfo_image, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo_image.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo_image.pNext = NULL;
    vkMemoryAllocateInfo_image.allocationSize = vkMemoryRequirements_image.size;
    vkMemoryAllocateInfo_image.memoryTypeIndex = 0;
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements_image.memoryTypeBits & 1) == 1)
        {
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT)
            {
                vkMemoryAllocateInfo_image.memoryTypeIndex = i;
                break;
            }
        }
        
        vkMemoryRequirements_image.memoryTypeBits >>= 1;
        
    }

    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo_image, NULL, &vkDeviceMemory_Texture);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkAllocateMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkAllocateMemory() is succeeded \n");
        
    }
    
    vkResult = vkBindImageMemory(vkDevice, vkImage_Texture, vkDeviceMemory_Texture, 0);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkBindImageMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkBindImageMemory() is succeeded \n");
        
    }
    
    // step 4 send "image transition layout" to vulkan
    
    VkCommandBufferAllocateInfo vkCommandBufferAllocateInfo_transition_image_layout;
    
    memset((void*)&vkCommandBufferAllocateInfo_transition_image_layout, 0, sizeof(VkCommandBufferAllocateInfo));

    vkCommandBufferAllocateInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
    vkCommandBufferAllocateInfo_transition_image_layout.pNext = NULL;
    vkCommandBufferAllocateInfo_transition_image_layout.commandPool = vkCommandPool;
    vkCommandBufferAllocateInfo_transition_image_layout.commandBufferCount = 1;
    vkCommandBufferAllocateInfo_transition_image_layout.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    
    VkCommandBuffer vkCommandBuffer_transition_image_layout = (VkCommandBuffer) VK_NULL_HANDLE;
    
    vkResult = vkAllocateCommandBuffers(vkDevice, &vkCommandBufferAllocateInfo_transition_image_layout, &vkCommandBuffer_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is failed for vkCommandBuffer_transition_image_layout (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is succeeded for vkCommandBuffer_transition_image_layout\n");
        
    }
    
    VkCommandBufferBeginInfo vkCommandBufferBeginInfo_transition_image_layout;
    
    memset((void*)&vkCommandBufferBeginInfo_transition_image_layout, 0, sizeof(VkCommandBufferBeginInfo));
    
    vkCommandBufferBeginInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
    vkCommandBufferBeginInfo_transition_image_layout.pNext = NULL;
    vkCommandBufferBeginInfo_transition_image_layout.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    
    vkResult = vkBeginCommandBuffer(vkCommandBuffer_transition_image_layout, &vkCommandBufferBeginInfo_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is failed\n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is succeeded \n");
        
    }
    
    VkPipelineStageFlags vkPipelineStageFlags_source = 0;
    VkPipelineStageFlags vkPipelineStageFlags_destination = 0;
    
    VkImageMemoryBarrier vkImageMemoryBarrier;
    
    memset((void*)&vkImageMemoryBarrier, 0, sizeof(VkImageMemoryBarrier));
    
    vkImageMemoryBarrier.sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER;
    vkImageMemoryBarrier.pNext = NULL;
    vkImageMemoryBarrier.oldLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    vkImageMemoryBarrier.newLayout = VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL;
    vkImageMemoryBarrier.srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    vkImageMemoryBarrier.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    
    vkImageMemoryBarrier.image = vkImage_Texture;
    
    vkImageMemoryBarrier.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    vkImageMemoryBarrier.subresourceRange.baseArrayLayer = 0;
    vkImageMemoryBarrier.subresourceRange.baseMipLevel = 0;
    vkImageMemoryBarrier.subresourceRange.layerCount = 1;
    vkImageMemoryBarrier.subresourceRange.levelCount = 1;
    
    if ((vkImageMemoryBarrier.oldLayout == VK_IMAGE_LAYOUT_UNDEFINED) && (vkImageMemoryBarrier.newLayout == VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL))
    {
        vkImageMemoryBarrier.srcAccessMask = 0;
        vkImageMemoryBarrier.dstAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        
        vkPipelineStageFlags_source = VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT;
        vkPipelineStageFlags_destination = VK_PIPELINE_STAGE_TRANSFER_BIT;
        
        
    }
    else if ((vkImageMemoryBarrier.oldLayout == VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL) && (vkImageMemoryBarrier.newLayout == VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL))
    {
        vkImageMemoryBarrier.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        vkImageMemoryBarrier.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
        
        vkPipelineStageFlags_source = VK_PIPELINE_STAGE_TRANSFER_BIT;
        vkPipelineStageFlags_destination = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT;
        
    }
    else
    {
        fprintf(gpFILE, "createTexture() --> Unsupported texture layout transition\n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
        
    }
    
    
    vkCmdPipelineBarrier(vkCommandBuffer_transition_image_layout,
                        vkPipelineStageFlags_source,
                        vkPipelineStageFlags_destination,
                        0,
                        0,
                        NULL,
                        0,
                        NULL,
                        1,
                        &vkImageMemoryBarrier);
    
    
    vkResult = vkEndCommandBuffer(vkCommandBuffer_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is failed for vkCommandBuffer_transition_image_layout \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is succeeded for vkCommandBuffer_transition_image_layout \n");
        
    }
    
    
    VkSubmitInfo vkSubmitInfo_transition_image_layout;
    
    memset((void*)&vkSubmitInfo_transition_image_layout, 0, sizeof(VkSubmitInfo));
    
    vkSubmitInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    vkSubmitInfo_transition_image_layout.pNext = 0;
    vkSubmitInfo_transition_image_layout.commandBufferCount = 1;
    vkSubmitInfo_transition_image_layout.pCommandBuffers = &vkCommandBuffer_transition_image_layout;
    
    vkResult = vkQueueSubmit(vkQueue, 1, &vkSubmitInfo_transition_image_layout, (VkFence) VK_NULL_HANDLE);
    
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is failed for vkSubmitInfo_transition_image_layout \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is succeeded for vkSubmitInfo_transition_image_layout \n");
        
    }
    
    vkResult = vkQueueWaitIdle(vkQueue);
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is failed\n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is succeeded \n");
        
    }
    
    vkFreeCommandBuffers(vkDevice, vkCommandPool, 1, &vkCommandBuffer_transition_image_layout);
    
    // step 5
    
    VkCommandBufferAllocateInfo vkCommandBufferAllocateInfo_buffer_to_image_copy;
    
    memset((void*)&vkCommandBufferAllocateInfo_buffer_to_image_copy, 0, sizeof(VkCommandBufferAllocateInfo));

    vkCommandBufferAllocateInfo_buffer_to_image_copy.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
    vkCommandBufferAllocateInfo_buffer_to_image_copy.pNext = NULL;
    vkCommandBufferAllocateInfo_buffer_to_image_copy.commandPool = vkCommandPool;
    vkCommandBufferAllocateInfo_buffer_to_image_copy.commandBufferCount = 1;
    vkCommandBufferAllocateInfo_buffer_to_image_copy.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    
    VkCommandBuffer vkCommandBuffer_buffer_to_image_copy = (VkCommandBuffer) VK_NULL_HANDLE;
    
    vkResult = vkAllocateCommandBuffers(vkDevice, &vkCommandBufferAllocateInfo_buffer_to_image_copy, &vkCommandBuffer_buffer_to_image_copy);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is failed for vkCommandBufferAllocateInfo_buffer_to_image_copy (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is succeeded for vkCommandBufferAllocateInfo_buffer_to_image_copy \n" );
        
    }
        
    VkCommandBufferBeginInfo vkCommandBufferBeginInfo_buffer_to_image_copy;
    
    memset((void*)&vkCommandBufferBeginInfo_buffer_to_image_copy, 0, sizeof(VkCommandBufferBeginInfo));
    
    vkCommandBufferBeginInfo_buffer_to_image_copy.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
    vkCommandBufferBeginInfo_buffer_to_image_copy.pNext = NULL;
    vkCommandBufferBeginInfo_buffer_to_image_copy.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    
    vkResult = vkBeginCommandBuffer(vkCommandBuffer_buffer_to_image_copy, &vkCommandBufferBeginInfo_buffer_to_image_copy);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is failed for vkCommandBufferBeginInfo_buffer_to_image_copy \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is succeeded for vkCommandBufferBeginInfo_buffer_to_image_copy \n");
        
    }

    VkBufferImageCopy vkBufferImageCopy;
    
    memset((void*)&vkBufferImageCopy, 0, sizeof(VkBufferImageCopy));
    
    vkBufferImageCopy.bufferOffset = 0;
    vkBufferImageCopy.bufferRowLength = 0;
    vkBufferImageCopy.bufferImageHeight = 0;
    vkBufferImageCopy.imageSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    vkBufferImageCopy.imageSubresource.mipLevel = 0;
    vkBufferImageCopy.imageSubresource.baseArrayLayer = 0;
    vkBufferImageCopy.imageSubresource.layerCount = 1;
    // vkBufferImageCopy.imageSubresource.levelCount = 1;
    vkBufferImageCopy.imageOffset.x = 0;
    vkBufferImageCopy.imageOffset.y = 0;
    vkBufferImageCopy.imageOffset.z = 0;
    vkBufferImageCopy.imageExtent.width = texture_width;
    vkBufferImageCopy.imageExtent.height = texture_height;
    vkBufferImageCopy.imageExtent.depth = 1;
    
    vkCmdCopyBufferToImage(vkCommandBuffer_buffer_to_image_copy,
                            vkBuffer_stagingBuffer,
                            vkImage_Texture,
                            VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
                            1,
                            &vkBufferImageCopy);
    
    vkResult = vkEndCommandBuffer(vkCommandBuffer_buffer_to_image_copy);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is failed for vkCommandBuffer_buffer_to_image_copy \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is succeeded for vkCommandBuffer_buffer_to_image_copy \n");
        
    }
    
    
    VkSubmitInfo vkSubmitInfo_buffer_to_image_copy;
    
    memset((void*)&vkSubmitInfo_buffer_to_image_copy, 0, sizeof(VkSubmitInfo));
    
    vkSubmitInfo_buffer_to_image_copy.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    vkSubmitInfo_buffer_to_image_copy.pNext = 0;
    vkSubmitInfo_buffer_to_image_copy.commandBufferCount = 1;
    vkSubmitInfo_buffer_to_image_copy.pCommandBuffers = &vkCommandBuffer_buffer_to_image_copy;
    
    vkResult = vkQueueSubmit(vkQueue, 1, &vkSubmitInfo_buffer_to_image_copy, (VkFence) VK_NULL_HANDLE);
    
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is failed for vkSubmitInfo_buffer_to_image_copy \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is succeeded for vkSubmitInfo_buffer_to_image_copy \n");
        
    }
    
    vkResult = vkQueueWaitIdle(vkQueue);
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is failed\n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is succeeded \n");
        
    }
    
    vkFreeCommandBuffers(vkDevice, vkCommandPool, 1, &vkCommandBuffer_buffer_to_image_copy);
    
    
    // step 6
    
    
    
    memset((void*)&vkCommandBufferAllocateInfo_transition_image_layout, 0, sizeof(VkCommandBufferAllocateInfo));

    vkCommandBufferAllocateInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
    vkCommandBufferAllocateInfo_transition_image_layout.pNext = NULL;
    vkCommandBufferAllocateInfo_transition_image_layout.commandPool = vkCommandPool;
    vkCommandBufferAllocateInfo_transition_image_layout.commandBufferCount = 1;
    vkCommandBufferAllocateInfo_transition_image_layout.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    
    vkCommandBuffer_transition_image_layout = (VkCommandBuffer) VK_NULL_HANDLE;
    
    vkResult = vkAllocateCommandBuffers(vkDevice, &vkCommandBufferAllocateInfo_transition_image_layout, &vkCommandBuffer_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is failed  (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkAllocateCommandBuffers() is succeeded \n");
        
    }
    
    
    memset((void*)&vkCommandBufferBeginInfo_transition_image_layout, 0, sizeof(VkCommandBufferBeginInfo));
    
    vkCommandBufferBeginInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
    vkCommandBufferBeginInfo_transition_image_layout.pNext = NULL;
    vkCommandBufferBeginInfo_transition_image_layout.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    
    vkResult = vkBeginCommandBuffer(vkCommandBuffer_transition_image_layout, &vkCommandBufferBeginInfo_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is failed\n");
        return(vkResult);
    }
    else
    {
            
            fprintf(gpFILE, "createTexture() -->  vkBeginCommandBuffer() is succeeded \n");
            
        }
        
    
    vkPipelineStageFlags_source = 0;
    vkPipelineStageFlags_destination = 0;
    
    memset((void*)&vkImageMemoryBarrier, 0, sizeof(VkImageMemoryBarrier));
    
    vkImageMemoryBarrier.sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER;
    vkImageMemoryBarrier.pNext = NULL;
    vkImageMemoryBarrier.oldLayout = VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL;
    vkImageMemoryBarrier.newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    vkImageMemoryBarrier.srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    vkImageMemoryBarrier.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    
    vkImageMemoryBarrier.image = vkImage_Texture;
    
    vkImageMemoryBarrier.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    vkImageMemoryBarrier.subresourceRange.baseArrayLayer = 0;
    vkImageMemoryBarrier.subresourceRange.baseMipLevel = 0;
    vkImageMemoryBarrier.subresourceRange.layerCount = 1;
    vkImageMemoryBarrier.subresourceRange.levelCount = 1;
    
    if ((vkImageMemoryBarrier.oldLayout == VK_IMAGE_LAYOUT_UNDEFINED) && (vkImageMemoryBarrier.newLayout == VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL))
    {
        vkImageMemoryBarrier.srcAccessMask = 0;
        vkImageMemoryBarrier.dstAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        
        vkPipelineStageFlags_source = VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT;
        vkPipelineStageFlags_destination = VK_PIPELINE_STAGE_TRANSFER_BIT;
        
        
    }
    else if ((vkImageMemoryBarrier.oldLayout == VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL) && (vkImageMemoryBarrier.newLayout == VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL))
    {
        vkImageMemoryBarrier.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        vkImageMemoryBarrier.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
        
        vkPipelineStageFlags_source = VK_PIPELINE_STAGE_TRANSFER_BIT;
        vkPipelineStageFlags_destination = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT;
        
    }
    else
    {
        fprintf(gpFILE, "createTexture() --> Unsupported texture layout transition for 2nd time \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
        
    }
    
    
    vkCmdPipelineBarrier(vkCommandBuffer_transition_image_layout,
                        vkPipelineStageFlags_source,
                        vkPipelineStageFlags_destination,
                        0,
                        0,
                        NULL,
                        0,
                        NULL,
                        1,
                        &vkImageMemoryBarrier);
    
    
    vkResult = vkEndCommandBuffer(vkCommandBuffer_transition_image_layout);
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is failed for vkCommandBuffer_transition_image_layout \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkEndCommandBuffer() is succeeded for vkCommandBuffer_transition_image_layout \n");
        
    }
    
    
    
    memset((void*)&vkSubmitInfo_transition_image_layout, 0, sizeof(VkSubmitInfo));
    
    vkSubmitInfo_transition_image_layout.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    vkSubmitInfo_transition_image_layout.pNext = 0;
    vkSubmitInfo_transition_image_layout.commandBufferCount = 1;
    vkSubmitInfo_transition_image_layout.pCommandBuffers = &vkCommandBuffer_transition_image_layout;
    
    vkResult = vkQueueSubmit(vkQueue, 1, &vkSubmitInfo_transition_image_layout, (VkFence) VK_NULL_HANDLE);
    
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is failed for vkSubmitInfo_transition_image_layout \n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueSubmit() is succeeded for vkSubmitInfo_transition_image_layout \n");
        
    }
    
    vkResult = vkQueueWaitIdle(vkQueue);
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is failed\n");
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() -->  vkQueueWaitIdle() is succeeded \n");
        
    }
    
    vkFreeCommandBuffers(vkDevice, vkCommandPool, 1, &vkCommandBuffer_transition_image_layout);
    

    // step 7 uninitialize staging buffer and its memory
    
    if (vkBuffer_stagingBuffer)
    {
        vkDestroyBuffer(vkDevice, vkBuffer_stagingBuffer, NULL);
        vkBuffer_stagingBuffer =(VkBuffer) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "createTexture() --> vkBuffer_stagingBuffer is free\n");
        
    }
        
    if (vkDeviceMemory_stagingBuffer)
    {
        vkFreeMemory(vkDevice, vkDeviceMemory_stagingBuffer, NULL);
        
        vkDeviceMemory_stagingBuffer = (VkDeviceMemory) VK_NULL_HANDLE;
        
        fprintf(gpFILE, "createTexture() --> vkDeviceMemory_stagingBuffer is free\n");
        
    }
    
    // step 8 - create Image View for texture
    
    VkImageViewCreateInfo vkImageViewCreateInfo;
    
    memset((void*)&vkImageViewCreateInfo, 0, sizeof(VkImageViewCreateInfo));
    
    vkImageViewCreateInfo.sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO;
    vkImageViewCreateInfo.pNext = NULL;
    vkImageViewCreateInfo.flags = 0;
    vkImageViewCreateInfo.format = VK_FORMAT_R8G8B8A8_UNORM;
    
    // Image - resource, Image View - sub resource. subResource Image madhlach asta
    vkImageViewCreateInfo.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    vkImageViewCreateInfo.subresourceRange.baseMipLevel = 0;
    vkImageViewCreateInfo.subresourceRange.levelCount = 1;
    vkImageViewCreateInfo.subresourceRange.baseArrayLayer = 0;
    vkImageViewCreateInfo.subresourceRange.layerCount = 1;
    vkImageViewCreateInfo.viewType = VK_IMAGE_VIEW_TYPE_2D;
    vkImageViewCreateInfo.image = vkImage_Texture;
    
    vkResult = vkCreateImageView(vkDevice, &vkImageViewCreateInfo, NULL, &vkImageView_Texture);
        
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() --> vkCreateImageViews() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() --> vkCreateImageViews() is succeeded \n");
        
    }
    
    // step 9 create sampler
    
    VkSamplerCreateInfo vkSamplerCreateInfo;
    
    memset((void*)&vkSamplerCreateInfo, 0, sizeof(VkSamplerCreateInfo));
    
    vkSamplerCreateInfo.sType = VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO;
    vkSamplerCreateInfo.pNext = NULL;
    vkSamplerCreateInfo.magFilter = VK_FILTER_LINEAR;
    vkSamplerCreateInfo.minFilter = VK_FILTER_LINEAR;
    vkSamplerCreateInfo.mipmapMode = VK_SAMPLER_MIPMAP_MODE_LINEAR;
    vkSamplerCreateInfo.addressModeU = VK_SAMPLER_ADDRESS_MODE_REPEAT;
    vkSamplerCreateInfo.addressModeV = VK_SAMPLER_ADDRESS_MODE_REPEAT;
    vkSamplerCreateInfo.addressModeW = VK_SAMPLER_ADDRESS_MODE_REPEAT;
    vkSamplerCreateInfo.anisotropyEnable = VK_FALSE;
    vkSamplerCreateInfo.maxAnisotropy = 16;
    vkSamplerCreateInfo.borderColor = VK_BORDER_COLOR_INT_OPAQUE_BLACK;
    vkSamplerCreateInfo.unnormalizedCoordinates = VK_FALSE;
    vkSamplerCreateInfo.compareEnable = VK_FALSE;
    vkSamplerCreateInfo.compareOp = VK_COMPARE_OP_ALWAYS;
    
    vkResult = vkCreateSampler(vkDevice, &vkSamplerCreateInfo, NULL, &vkSampler_Texture);
    
    
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createTexture() --> vkCreateSampler() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createTexture() --> vkCreateSampler() is succeeded \n");
        
    }

    return(vkResult);

}


// create uniform buffer
-(VkResult) createUniformBuffer
{
    
    
    // local variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    
    
    VkBufferCreateInfo vkBufferCreateInfo;
    
    memset((void*)&vkBufferCreateInfo, 0, sizeof(VkBufferCreateInfo));
    
    vkBufferCreateInfo.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO;
    vkBufferCreateInfo.pNext = NULL;
    vkBufferCreateInfo.flags = 0;    // valid flags are used in scattered buffers
    vkBufferCreateInfo.size = sizeof(MyUniformData);
    vkBufferCreateInfo.usage = VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT;
    
    memset((void*)&uniformData, 0, sizeof(UniformData));
    
    vkResult = vkCreateBuffer(vkDevice, &vkBufferCreateInfo, NULL, &uniformData.vkBuffer);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkCreateBuffer() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkCreateBuffer() is succeeded \n");
        
    }
    
    VkMemoryRequirements vkMemoryRequirements;
    
    memset((void*)&vkMemoryRequirements, 0, sizeof(VkMemoryRequirements));
    
    vkGetBufferMemoryRequirements(vkDevice, uniformData.vkBuffer, &vkMemoryRequirements);
    
    VkMemoryAllocateInfo vkMemoryAllocateInfo;
    
    memset((void*)&vkMemoryAllocateInfo, 0, sizeof(VkMemoryAllocateInfo));
    
    vkMemoryAllocateInfo.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    vkMemoryAllocateInfo.pNext = NULL;
    vkMemoryAllocateInfo.allocationSize = vkMemoryRequirements.size;
    vkMemoryAllocateInfo.memoryTypeIndex = 0;
    
    // macOS changes
    VkBool32 foundMatchingMemoryType_Uniform = VK_FALSE;
    
    for (uint32_t i = 0; i < vkPhysicalDeviceMemoryProperties.memoryTypeCount; i++)
    {
        if ((vkMemoryRequirements.memoryTypeBits & 1) == 1)
        {
            if (vkPhysicalDeviceMemoryProperties.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT)
            {
                vkMemoryAllocateInfo.memoryTypeIndex = i;
                foundMatchingMemoryType_Uniform = VK_TRUE;
                break;
            }
        }
        
        vkMemoryRequirements.memoryTypeBits >>= 1;
        
    }
    
    // macOS changes
    if (foundMatchingMemoryType_Uniform == VK_FALSE)
    {
        vkResult = VK_ERROR_OUT_OF_DEVICE_MEMORY;
        fprintf(gpFILE, "createUniformBuffer() --> No Matching uniform local memory found\n");
                return(vkResult);
        
    }
    
    vkResult = vkAllocateMemory(vkDevice, &vkMemoryAllocateInfo, NULL, &uniformData.vkDeviceMemory);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkAllocateMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkAllocateMemory() is succeeded \n");
        
    }
    
    
    vkResult = vkBindBufferMemory(vkDevice, uniformData.vkBuffer, uniformData.vkDeviceMemory, 0);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkBindBufferMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  vkBindBufferMemory() is succeeded \n");
        
    }
    
    // call update uniform buffer
    
    vkResult = [self updateUniformBuffer];
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  updateUniformBuffer() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createUniformBuffer() -->  updateUniformBuffer() is succeeded \n");
        
    }
    
    return(vkResult);
    
}

-(VkResult) updateUniformBuffer
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    MyUniformData myUniformData;
    
    memset((void*)&myUniformData, 0, sizeof(MyUniformData));
    
    // update matrices
    myUniformData.modelMatrix = glm::mat4(1.0);
    glm::mat4 translationMatrix = glm::mat4(1.0f);
    translationMatrix = glm::translate(glm::mat4(1.0f),glm::vec3(0.0f, 0.0f, -4.0f));
    glm::mat4 rotationMatrix = glm::mat4(1.0);
    rotationMatrix = glm::rotate(glm::mat4(1.0f), glm::radians(angle), glm::vec3(0.0f, 1.0f, 0.0f));
    myUniformData.modelMatrix = translationMatrix * rotationMatrix;
    myUniformData.viewMatrix = glm::mat4(1.0);
    glm::mat4 perspectiveProjectionMatrix = glm::mat4(1.0);
    
    
    
    
    
    
    perspectiveProjectionMatrix = glm::perspective(
                                                   glm::radians(45.0f),
                                                   (float)winWidth/(float)winHeight,
                                                   0.1f,
                                                   100.0f);
    
    perspectiveProjectionMatrix [1] [1] = perspectiveProjectionMatrix [1] [1] * (-1.0f);    // 2n/t-b - perspectiveProjectionMatrix RTR
    
    
    
    myUniformData.projectionMatrix = perspectiveProjectionMatrix;
    
    void *data = NULL;
    
    // map uniform buffer
    vkResult = vkMapMemory(vkDevice,
                           uniformData.vkDeviceMemory,
                           0,
                           sizeof(MyUniformData),
                           0,
                           &data
                           );
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "updateUniformBuffer() -->  vkMapMemory() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    
    // copy the data
    memcpy(data,
           &myUniformData,
           sizeof(MyUniformData));
    
    // unmap the memory
    vkUnmapMemory(vkDevice, uniformData.vkDeviceMemory);
    
    return(vkResult);
    
}

// create shaders
-(VkResult) createShaders
{
    // variable
    
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // for vertex shader
    
    NSBundle* appBundle = [NSBundle mainBundle];
    
    NSString* appDirName = [appBundle bundlePath];
    NSString* parentDirPath = [appDirName stringByDeletingLastPathComponent];
    
    const char* szFileName = "Shader.vert.spv";
    
    NSString* shaderFileNameWithPath = [NSString stringWithFormat:@"%@/%s", parentDirPath,szFileName];
    
    const char* pszShaderFileNameWithPath = [shaderFileNameWithPath cStringUsingEncoding:NSASCIIStringEncoding];
    
    FILE *fp = NULL;
    
    size_t size;
    
    fp = fopen(pszShaderFileNameWithPath, "rb");    // read and binary
    
    if (fp == NULL)
    {
        fprintf(gpFILE, "createShaders() --> failed to open vertex shader SPIR-V file \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createShaders() --> succedded to open vertex shader SPIR-V file \n");
    }
    
    fseek(fp, 0L, SEEK_END);
    
    size = ftell(fp);
    
    if (size == 0)
    {
        fprintf(gpFILE, "createShaders() --> gave SPIR-V vertex shader size as zero \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    
    fseek(fp, 0L, SEEK_SET);
    
    char* shaderData = (char*)malloc(sizeof(char)* size);
    
    size_t retVal = fread(shaderData, size, 1, fp);
    
    if (retVal != 1)
    {
        fprintf(gpFILE, "createShaders() --> failed to read the vertex SPIR-V shader file \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
        
    }
    else
    {
        fprintf(gpFILE, "createShaders() --> succedded to read the vertex SPIR-V shader file \n");
        
    }
    
    fclose(fp);
    
    VkShaderModuleCreateInfo vkShaderModuleCreateInfo;
    
    memset((void*)&vkShaderModuleCreateInfo, 0, sizeof(VkShaderModuleCreateInfo));
    
    vkShaderModuleCreateInfo.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO;
    vkShaderModuleCreateInfo.pNext = NULL;
    vkShaderModuleCreateInfo.flags = 0;         // reserved for future use
    vkShaderModuleCreateInfo.codeSize = size;
    vkShaderModuleCreateInfo.pCode = (uint32_t*)shaderData;
    
    
    vkResult = vkCreateShaderModule(vkDevice, &vkShaderModuleCreateInfo, NULL, &vkShaderModule_vertex_shader);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createShaders() -->  vkCreateShaderModule() is failed for vertex shader (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createShaders() -->  vkCreateShaderModule() is succeeded for vertex shader \n");
        
    }
    
    if (shaderData)
    {
        free(shaderData);
        shaderData = NULL;
    }
    
    
    fprintf(gpFILE, "createShaders() --> vertex shader module successfully created\n");
    
    // for fragment shader
    
    szFileName = "Shader.frag.spv";
    
    shaderFileNameWithPath = [NSString stringWithFormat:@"%@/%s", parentDirPath,szFileName];
    
    pszShaderFileNameWithPath = [shaderFileNameWithPath cStringUsingEncoding:NSASCIIStringEncoding];
    
    fp = NULL;
    
    size = 0;
    
    fp = fopen(pszShaderFileNameWithPath, "rb");    // read and binary
    
    if (fp == NULL)
    {
        
        fprintf(gpFILE, "createShaders() --> failed to open fragment shader SPIR-V file \n");
        fflush(gpFILE);
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    else
    {
        fprintf(gpFILE, "createShaders() --> succedded to open fragment shader SPIR-V file \n");
    }
    
    
    
    fseek(fp, 0L, SEEK_END);
    
    size = ftell(fp);
    
    if (size == 0)
    {
        fprintf(gpFILE, "createShaders() --> gave SPIR-V fragment shader size as zero \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
    }
    
    
    fseek(fp, 0L, SEEK_SET);
    
    shaderData = (char*)malloc(sizeof(char)* size);
    
    retVal = fread(shaderData, size, 1, fp);
    
    if (retVal != 1)
    {
        fprintf(gpFILE, "createShaders() --> failed to read the fragment SPIR-V shader file \n");
        vkResult = VK_ERROR_INITIALIZATION_FAILED;
        return(vkResult);
        
    }
    else
    {
        fprintf(gpFILE, "createShaders() --> succedded to read the fragment SPIR-V shader file \n");
        
    }
    
    fclose(fp);
    
    
    
    memset((void*)&vkShaderModuleCreateInfo, 0, sizeof(VkShaderModuleCreateInfo));
    
    vkShaderModuleCreateInfo.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO;
    vkShaderModuleCreateInfo.pNext = NULL;
    vkShaderModuleCreateInfo.flags = 0;         // reserved for future use
    vkShaderModuleCreateInfo.codeSize = size;
    vkShaderModuleCreateInfo.pCode = (uint32_t*)shaderData;
    
    
    vkResult = vkCreateShaderModule(vkDevice, &vkShaderModuleCreateInfo, NULL, &vkShaderModule_fragment_shader);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createShaders() -->  vkCreateShaderModule() is failed for fragment shader (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createShaders() -->  vkCreateShaderModule() is succeeded for fragment shader\n");
        
    }
    
    if (shaderData)
    {
        free(shaderData);
        shaderData = NULL;
    }
    
    
    fprintf(gpFILE, "createShaders() --> fragment shader module successfully created\n");
    
    
    return(vkResult);
}


// descriptor set layout
-(VkResult) createDescriptorSetLayout
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    // initialize descriptor set binding
    
    VkDescriptorSetLayoutBinding vkDescriptorSetLayoutBinding_array[2];        // 0th index is for uniform, 1st index for texture
    
    memset((void*)vkDescriptorSetLayoutBinding_array, 0, sizeof(VkDescriptorSetLayoutBinding) * _ARRAYSIZE(vkDescriptorSetLayoutBinding_array));
    
    // for MVP uniform
    vkDescriptorSetLayoutBinding_array[0].descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
    vkDescriptorSetLayoutBinding_array[0].binding = 0; // this refers to binding=0 in vertex shader
    vkDescriptorSetLayoutBinding_array[0].descriptorCount = 1;
    vkDescriptorSetLayoutBinding_array[0].stageFlags = VK_SHADER_STAGE_VERTEX_BIT;
    vkDescriptorSetLayoutBinding_array[0].pImmutableSamplers = NULL ;
    
    
    // for texture image and sampler
    vkDescriptorSetLayoutBinding_array[1].descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    vkDescriptorSetLayoutBinding_array[1].binding = 1; // this refers to binding=1 in fragment shader
    vkDescriptorSetLayoutBinding_array[1].descriptorCount = 1;
    vkDescriptorSetLayoutBinding_array[1].stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT;
    vkDescriptorSetLayoutBinding_array[1].pImmutableSamplers = NULL ;
    
    VkDescriptorSetLayoutCreateInfo vkDescriptorSetLayoutCreateInfo;
    
    memset((void*)&vkDescriptorSetLayoutCreateInfo, 0, sizeof(VkDescriptorSetLayoutCreateInfo));
    
    vkDescriptorSetLayoutCreateInfo.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO;
    vkDescriptorSetLayoutCreateInfo.pNext = NULL;
    vkDescriptorSetLayoutCreateInfo.flags = 0;    // reserved
    vkDescriptorSetLayoutCreateInfo.bindingCount = _ARRAYSIZE(vkDescriptorSetLayoutBinding_array);        // descriptor set nahiye ka descriptor nahiye
    vkDescriptorSetLayoutCreateInfo.pBindings = vkDescriptorSetLayoutBinding_array;
    
    vkResult = vkCreateDescriptorSetLayout(vkDevice, &vkDescriptorSetLayoutCreateInfo, NULL, &vkDescriptorSetLayout);
    if (vkResult != VK_SUCCESS)
    {

        fprintf(gpFILE, "createDescriptorSetLayout() -->  vkCreateDescriptorSetLayout() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createDescriptorSetLayout() -->  vkCreateDescriptorSetLayout() is succeeded \n");
        
    }
    
    
    return(vkResult);
    
    
}

// pipeline layout

-(VkResult) createPipelineLayout
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    VkPipelineLayoutCreateInfo vkPipelineLayoutCreateInfo;
    
    memset((void*)&vkPipelineLayoutCreateInfo, 0, sizeof(VkPipelineLayoutCreateInfo));
    
    
    vkPipelineLayoutCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO;
    vkPipelineLayoutCreateInfo.pNext = NULL;
    vkPipelineLayoutCreateInfo.flags = 0;    // reserved
    vkPipelineLayoutCreateInfo.setLayoutCount = 1;
    vkPipelineLayoutCreateInfo.pSetLayouts = &vkDescriptorSetLayout;
    vkPipelineLayoutCreateInfo.pushConstantRangeCount = 0;
    vkPipelineLayoutCreateInfo.pPushConstantRanges = NULL;
    
    vkResult = vkCreatePipelineLayout(vkDevice,  &vkPipelineLayoutCreateInfo, NULL, &vkPipelineLayout);
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createPipelineLayout() -->  vkCreatePipelineLayout() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createPipelineLayout() -->  vkCreatePipelineLayout() is succeeded \n");
        
    }
    
    
    
    return(vkResult);
    
    
}

// descriptor pool
-(VkResult) createDescriptorPool
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    
    // code
    // before creating actual descriptor pool, vulkan expects descriptor pool size
    VkDescriptorPoolSize vkDescriptorPoolSize_array[2]; // 1 for MVP UBO, 2nd for Texture
    memset((void*)vkDescriptorPoolSize_array, 0, sizeof(VkDescriptorPoolSize) * _ARRAYSIZE(vkDescriptorPoolSize_array));
    
    // for MVP uniform
    vkDescriptorPoolSize_array[0].type = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
    vkDescriptorPoolSize_array[0].descriptorCount = 1;
    
    // for texture
    vkDescriptorPoolSize_array[1].type = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    vkDescriptorPoolSize_array[1].descriptorCount = 1;
    
    
    // create the pool
    VkDescriptorPoolCreateInfo vkDescriptorPoolCreateInfo;
    
    memset((void*)&vkDescriptorPoolCreateInfo, 0, sizeof(VkDescriptorPoolCreateInfo));
    vkDescriptorPoolCreateInfo.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO;
    vkDescriptorPoolCreateInfo.pNext = NULL;
    vkDescriptorPoolCreateInfo.flags = 0;
    vkDescriptorPoolCreateInfo.poolSizeCount = _ARRAYSIZE(vkDescriptorPoolSize_array);
    vkDescriptorPoolCreateInfo.pPoolSizes = vkDescriptorPoolSize_array;
    
    vkDescriptorPoolCreateInfo.maxSets = 2;
    
    
    vkResult = vkCreateDescriptorPool(vkDevice, &vkDescriptorPoolCreateInfo, NULL, &vkDescriptorPool);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createDescriptorPool() -->  vkCreateDescriptorPool() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createDescriptorPool() -->  vkCreateDescriptorPool() is succeeded \n");
        
    }
    
    
    return(vkResult);
}

// descriptor set
-(VkResult) createDescriptorSet
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    // initialize descriptor set allocation info
    VkDescriptorSetAllocateInfo vkDescriptorSetAllocateInfo;
    
    memset((void*)&vkDescriptorSetAllocateInfo, 0, sizeof(VkDescriptorSetAllocateInfo));
    vkDescriptorSetAllocateInfo.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO;
    vkDescriptorSetAllocateInfo.pNext = NULL;
    vkDescriptorSetAllocateInfo.descriptorPool = vkDescriptorPool;
    vkDescriptorSetAllocateInfo.descriptorSetCount = 1;
    vkDescriptorSetAllocateInfo.pSetLayouts = &vkDescriptorSetLayout;
    
    
    vkResult = vkAllocateDescriptorSets(vkDevice, &vkDescriptorSetAllocateInfo, &vkDescriptorSet);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createDescriptorSet() -->  vkAllocateDescriptorSets() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createDescriptorSet() -->  vkAllocateDescriptorSets() is succeeded \n");
        
    }
    
    
    
    
    // describe whether we want buffer as uniform or image as uniform
    VkDescriptorBufferInfo vkDescriptorBufferInfo;
    memset((void*)&vkDescriptorBufferInfo, 0, sizeof(VkDescriptorBufferInfo));
    
    vkDescriptorBufferInfo.buffer = uniformData.vkBuffer;
    vkDescriptorBufferInfo.offset = 0;
    vkDescriptorBufferInfo.range = sizeof(MyUniformData);
    
    

    
    // it is for texture image and sampler
    VkDescriptorImageInfo vkDescriptorImageInfo;
    
    memset((void*)&vkDescriptorImageInfo, 0, sizeof(VkDescriptorImageInfo));
    
    vkDescriptorImageInfo.imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    vkDescriptorImageInfo.imageView = vkImageView_Texture;
    vkDescriptorImageInfo.sampler = vkSampler_Texture;
    
    
   
    // now update the above descriptor set directly to the shader
    
    // there are two ways to update one writing directly to shaders or copying from one shader to another/
    // we will prepare directly writing to the shader. This requires initialization of following structure
    
    // for above two structures
    VkWriteDescriptorSet vkWriteDescriptorSet_array[2];
    memset((void*)vkWriteDescriptorSet_array, 0, sizeof(VkWriteDescriptorSet) * _ARRAYSIZE(vkWriteDescriptorSet_array));
    vkWriteDescriptorSet_array[0].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
    vkWriteDescriptorSet_array[0].dstSet = vkDescriptorSet;
    vkWriteDescriptorSet_array[0].dstArrayElement = 0;
    vkWriteDescriptorSet_array[0].descriptorCount = 1;
    vkWriteDescriptorSet_array[0].descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
    vkWriteDescriptorSet_array[0].pBufferInfo = &vkDescriptorBufferInfo;
    vkWriteDescriptorSet_array[0].pImageInfo = NULL;
    vkWriteDescriptorSet_array[0].pTexelBufferView = NULL;
    vkWriteDescriptorSet_array[0].dstBinding = 0;    // because our uniform is at binding 0 index in shader
    
    
    vkWriteDescriptorSet_array[1].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
    vkWriteDescriptorSet_array[1].dstSet = vkDescriptorSet;
    vkWriteDescriptorSet_array[1].dstArrayElement = 0;
    vkWriteDescriptorSet_array[1].descriptorCount = 1;
    vkWriteDescriptorSet_array[1].descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    vkWriteDescriptorSet_array[1].pBufferInfo = NULL;
    vkWriteDescriptorSet_array[1].pImageInfo = &vkDescriptorImageInfo;
    vkWriteDescriptorSet_array[1].pTexelBufferView = NULL;
    vkWriteDescriptorSet_array[1].dstBinding = 1;
    
    
    fprintf(gpFILE, "test\n");
    fflush(gpFILE);
    
    vkUpdateDescriptorSets(vkDevice, _ARRAYSIZE(vkWriteDescriptorSet_array), vkWriteDescriptorSet_array, 0, NULL);
    
    
    
    fprintf(gpFILE, "createDescriptorSet() --> vkUpdateDescriptorSets() completed successfully\n");
        
    return(vkResult);
}

// RenderPass
-(VkResult) createRenderPass
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // declare and initialize VkAttachmentDescription
    
    VkAttachmentDescription vkAttachmentDescription_array[2];    // now color and depth considered hence 2 for array
    
    memset((void*)vkAttachmentDescription_array, 0, sizeof(VkAttachmentDescription) * _ARRAYSIZE(vkAttachmentDescription_array));
    
    // for color
    vkAttachmentDescription_array[0].flags = 0;
    vkAttachmentDescription_array[0].format = vkFormat_color;
    vkAttachmentDescription_array[0].samples = VK_SAMPLE_COUNT_1_BIT;
    vkAttachmentDescription_array[0].loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
    vkAttachmentDescription_array[0].storeOp = VK_ATTACHMENT_STORE_OP_STORE;
    vkAttachmentDescription_array[0].stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    vkAttachmentDescription_array[0].stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    vkAttachmentDescription_array[0].initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    vkAttachmentDescription_array[0].finalLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR ;
    
    
    // for depth
    
    vkAttachmentDescription_array[1].flags = 0;
    vkAttachmentDescription_array[1].format = vkFormat_depth;
    vkAttachmentDescription_array[1].samples = VK_SAMPLE_COUNT_1_BIT;
    vkAttachmentDescription_array[1].loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
    vkAttachmentDescription_array[1].storeOp = VK_ATTACHMENT_STORE_OP_STORE;
    vkAttachmentDescription_array[1].stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    vkAttachmentDescription_array[1].stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    vkAttachmentDescription_array[1].initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    vkAttachmentDescription_array[1].finalLayout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL ;
    
    // declare and initialize VkAttachmentReference
    
    // for color attachment
    VkAttachmentReference vkAttachmentReference_color;
    
    memset((void*)&vkAttachmentReference_color, 0, sizeof(VkAttachmentReference));
    
    vkAttachmentReference_color.attachment = 0;
    vkAttachmentReference_color.layout = VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL;
    
    
    // for depth attachment
    VkAttachmentReference vkAttachmentReference_depth;
    
    memset((void*)&vkAttachmentReference_depth, 0, sizeof(VkAttachmentReference));
    
    vkAttachmentReference_depth.attachment = 1;
    vkAttachmentReference_depth.layout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL;
    
    // declare and initialize VkSubpassDescription
    
    VkSubpassDescription vkSubpassDescripton;
    
    
    memset((void*) &vkSubpassDescripton, 0, sizeof(VkSubpassDescription));
    
    vkSubpassDescripton.flags = 0;
    vkSubpassDescripton.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
    vkSubpassDescripton.inputAttachmentCount = 0;
    vkSubpassDescripton.pInputAttachments = NULL;
    vkSubpassDescripton.colorAttachmentCount = 1;
    vkSubpassDescripton.pColorAttachments = &vkAttachmentReference_color;
    vkSubpassDescripton.pResolveAttachments = NULL;
    vkSubpassDescripton.pDepthStencilAttachment = &vkAttachmentReference_depth;
    vkSubpassDescripton.preserveAttachmentCount = 0;
    vkSubpassDescripton.pPreserveAttachments = NULL;
    
    
    // mac changes
    // if subpass dependency synchronization not used, code still works with no core validation error. But if synchronization validation layer enabled, then they may flag succ errors.
    VkSubpassDependency vkSubpassDependency_array [2];
    memset((void*)vkSubpassDependency_array, 0, sizeof(VkSubpassDependency) * _ARRAYSIZE(vkSubpassDependency_array));
    
    // color
    vkSubpassDependency_array[0].srcSubpass = VK_SUBPASS_EXTERNAL;
    vkSubpassDependency_array[0].dstSubpass = 0;
    vkSubpassDependency_array[0].srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    vkSubpassDependency_array[0].dstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    vkSubpassDependency_array[0].srcAccessMask = 0;
    vkSubpassDependency_array[0].dstAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
    vkSubpassDependency_array[0].dependencyFlags = VK_DEPENDENCY_BY_REGION_BIT;
    
    // depth
    vkSubpassDependency_array[1].srcSubpass = VK_SUBPASS_EXTERNAL;
    vkSubpassDependency_array[1].dstSubpass = 0;
    vkSubpassDependency_array[1].srcStageMask = VK_PIPELINE_STAGE_EARLY_FRAGMENT_TESTS_BIT | VK_PIPELINE_STAGE_LATE_FRAGMENT_TESTS_BIT;
    vkSubpassDependency_array[1].dstStageMask = VK_PIPELINE_STAGE_EARLY_FRAGMENT_TESTS_BIT | VK_PIPELINE_STAGE_LATE_FRAGMENT_TESTS_BIT;
    vkSubpassDependency_array[1].srcAccessMask = 0;
    vkSubpassDependency_array[1].dstAccessMask = VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT;
    vkSubpassDependency_array[1].dependencyFlags = VK_DEPENDENCY_BY_REGION_BIT;
    
    
    
    // declare and initialize VkRenderPassCreateInfo
    
    VkRenderPassCreateInfo vkRenderPassCreateInfo;
    
    memset((void *)&vkRenderPassCreateInfo, 0, sizeof(VkRenderPassCreateInfo));
    
    
    vkRenderPassCreateInfo.sType = VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO;
    vkRenderPassCreateInfo.pNext = NULL;
    vkRenderPassCreateInfo.flags = 0;
    vkRenderPassCreateInfo.attachmentCount = _ARRAYSIZE(vkAttachmentDescription_array);
    vkRenderPassCreateInfo.pAttachments = vkAttachmentDescription_array;
    vkRenderPassCreateInfo.subpassCount = 1;
    vkRenderPassCreateInfo.pSubpasses = &vkSubpassDescripton;
    vkRenderPassCreateInfo.dependencyCount = _ARRAYSIZE(vkSubpassDependency_array);
    vkRenderPassCreateInfo.pDependencies = vkSubpassDependency_array;
    
    // create renderpass
    
    vkResult = vkCreateRenderPass(vkDevice, &vkRenderPassCreateInfo, NULL, &vkRenderPass);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createRenderPass() -->  vkCreateRenderPass() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createRenderPass() -->  vkCreateRenderPass() is succeeded \n");
        
    }
    
    
    
    return(vkResult);
}

// Pipeline
-(VkResult) createPipeline
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    // vertex input state
    // vertex input state
    VkVertexInputBindingDescription vkVertexInputBindingDescription_array[2];
    memset((void*)vkVertexInputBindingDescription_array, 0, sizeof(VkVertexInputBindingDescription)* _ARRAYSIZE(vkVertexInputBindingDescription_array));
    
    // for vertex position
    vkVertexInputBindingDescription_array[0].binding = 0;    // corresponding to location 0 in vertex shader
    vkVertexInputBindingDescription_array[0].stride = sizeof(float) * 3;
    vkVertexInputBindingDescription_array[0].inputRate = VK_VERTEX_INPUT_RATE_VERTEX;
    
    // for vertex texcoords
    vkVertexInputBindingDescription_array[1].binding = 1; // corresponding to location 1 in vertex shader
    vkVertexInputBindingDescription_array[1].stride = sizeof(float) * 2;
    vkVertexInputBindingDescription_array[1].inputRate = VK_VERTEX_INPUT_RATE_VERTEX;
    
    
    VkVertexInputAttributeDescription vkVertexInputAttributeDescription_array[2];
    
    memset((void*)vkVertexInputAttributeDescription_array, 0 , sizeof(VkVertexInputAttributeDescription) * _ARRAYSIZE(vkVertexInputAttributeDescription_array));
    
    // for vertex position
    vkVertexInputAttributeDescription_array[0].location = 0;
    vkVertexInputAttributeDescription_array[0].binding = 0;
    vkVertexInputAttributeDescription_array[0].format = VK_FORMAT_R32G32B32_SFLOAT;
    vkVertexInputAttributeDescription_array[0].offset = 0;
    
    // for vertex texcoords
    vkVertexInputAttributeDescription_array[1].location = 1;
    vkVertexInputAttributeDescription_array[1].binding = 1;
    vkVertexInputAttributeDescription_array[1].format = VK_FORMAT_R32G32_SFLOAT;
    vkVertexInputAttributeDescription_array[1].offset = 0;
    
    
    
    VkPipelineVertexInputStateCreateInfo vkPipelineVertexInputStateCreateInfo;
    
    memset((void*)&vkPipelineVertexInputStateCreateInfo, 0, sizeof(VkPipelineVertexInputStateCreateInfo));
    vkPipelineVertexInputStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO;
    vkPipelineVertexInputStateCreateInfo.pNext = NULL;
    vkPipelineVertexInputStateCreateInfo.flags = 0;
    vkPipelineVertexInputStateCreateInfo.vertexBindingDescriptionCount = _ARRAYSIZE(vkVertexInputBindingDescription_array);
    vkPipelineVertexInputStateCreateInfo.pVertexBindingDescriptions = vkVertexInputBindingDescription_array;
    vkPipelineVertexInputStateCreateInfo.vertexAttributeDescriptionCount = _ARRAYSIZE(vkVertexInputAttributeDescription_array);
    vkPipelineVertexInputStateCreateInfo.pVertexAttributeDescriptions = vkVertexInputAttributeDescription_array;
    
    // input assembly state
    VkPipelineInputAssemblyStateCreateInfo vkPipelineInputAssemblyStateCreateInfo;
    
    memset((void*) &vkPipelineInputAssemblyStateCreateInfo, 0, sizeof(VkPipelineInputAssemblyStateCreateInfo));
    
    vkPipelineInputAssemblyStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO;
    vkPipelineInputAssemblyStateCreateInfo.pNext = NULL;
    vkPipelineInputAssemblyStateCreateInfo.flags = 0;
    vkPipelineInputAssemblyStateCreateInfo.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST ;
    
    // Rasterizer State
    
    VkPipelineRasterizationStateCreateInfo vkPipelineRasterizationStateCreateInfo;
    
    memset((void*)&vkPipelineRasterizationStateCreateInfo, 0, sizeof(VkPipelineRasterizationStateCreateInfo));
    
    vkPipelineRasterizationStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO;
    vkPipelineRasterizationStateCreateInfo.pNext = NULL;
    vkPipelineRasterizationStateCreateInfo.flags = 0;
    vkPipelineRasterizationStateCreateInfo.polygonMode = VK_POLYGON_MODE_FILL ;
    vkPipelineRasterizationStateCreateInfo.cullMode = VK_CULL_MODE_BACK_BIT;
    vkPipelineRasterizationStateCreateInfo.frontFace  = VK_FRONT_FACE_COUNTER_CLOCKWISE; // triangle winding order
   // vkPipelineRasterizationStateCreateInfo.frontFace  = VK_FRONT_FACE_CLOCKWISE; // triangle winding order
    
    vkPipelineRasterizationStateCreateInfo.lineWidth = 1.0f; // implementation dependent. In vulkan, linewidth needs to be atleast 1.0. Default 0 is not correct;
    
    // color blend state
    
    VkPipelineColorBlendAttachmentState vkPipelineColorBlendAttachmentState_array[1];
    memset((void*)vkPipelineColorBlendAttachmentState_array, 0, sizeof(VkPipelineColorBlendAttachmentState) * _ARRAYSIZE(vkPipelineColorBlendAttachmentState_array));
    
    vkPipelineColorBlendAttachmentState_array[0].colorWriteMask = 0xf;
    vkPipelineColorBlendAttachmentState_array[0].blendEnable = VK_FALSE;
    
    
    VkPipelineColorBlendStateCreateInfo vkPipelineColorBlendStateCreateInfo;
    
    memset((void*)&vkPipelineColorBlendStateCreateInfo, 0, sizeof(VkPipelineColorBlendStateCreateInfo));
    
    vkPipelineColorBlendStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO;
    vkPipelineColorBlendStateCreateInfo.pNext = NULL;
    vkPipelineColorBlendStateCreateInfo.flags = 0;
    vkPipelineColorBlendStateCreateInfo.attachmentCount = _ARRAYSIZE(vkPipelineColorBlendAttachmentState_array);
    vkPipelineColorBlendStateCreateInfo.pAttachments = vkPipelineColorBlendAttachmentState_array;
    
    
    // viewport scissor state
    
    VkPipelineViewportStateCreateInfo vkPipelineViewportStateCreateInfo;
    
    memset((void*)&vkPipelineViewportStateCreateInfo, 0, sizeof(VkPipelineViewportStateCreateInfo));
    
    vkPipelineViewportStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO;
    vkPipelineViewportStateCreateInfo.pNext = NULL;
    vkPipelineViewportStateCreateInfo.flags = 0;
    vkPipelineViewportStateCreateInfo.viewportCount = 1;
    
    memset((void*)&vkViewport, 0, sizeof(VkViewport));
    
    vkViewport.x = 0;
    vkViewport.y = 0;
    vkViewport.width = (float)vkExtent2D_Swapchain.width;
    vkViewport.height = (float)vkExtent2D_Swapchain.height;
    vkViewport.minDepth = 0.0f;
    vkViewport.maxDepth = 1.0f;
    
    
    
    vkPipelineViewportStateCreateInfo.pViewports = &vkViewport;
    vkPipelineViewportStateCreateInfo.scissorCount = 1;
    
    memset((void*)&vkRect2D_scissor , 0, sizeof(VkRect2D));
    vkRect2D_scissor.offset.x = 0;
    vkRect2D_scissor.offset.y = 0;
    vkRect2D_scissor.extent.width = vkExtent2D_Swapchain.width;
    vkRect2D_scissor.extent.height = vkExtent2D_Swapchain.height;
    
    vkPipelineViewportStateCreateInfo.pScissors = &vkRect2D_scissor;
    
    // depth stencil state
    
    // as we dont have depth yet, we can omit this state
    
    VkPipelineDepthStencilStateCreateInfo vkPipelineDepthStencilStateCreateInfo;
    
    memset((void*)&vkPipelineDepthStencilStateCreateInfo, 0, sizeof(VkPipelineDepthStencilStateCreateInfo));
    
    vkPipelineDepthStencilStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO;
    vkPipelineDepthStencilStateCreateInfo.pNext = NULL;
    vkPipelineDepthStencilStateCreateInfo.flags = 0;
    vkPipelineDepthStencilStateCreateInfo.depthTestEnable = VK_TRUE;
    vkPipelineDepthStencilStateCreateInfo.depthWriteEnable = VK_TRUE;
    vkPipelineDepthStencilStateCreateInfo.depthCompareOp = VK_COMPARE_OP_LESS_OR_EQUAL;
    vkPipelineDepthStencilStateCreateInfo.depthBoundsTestEnable = VK_FALSE;
    vkPipelineDepthStencilStateCreateInfo.back.failOp = VK_STENCIL_OP_KEEP;
    vkPipelineDepthStencilStateCreateInfo.back.passOp = VK_STENCIL_OP_KEEP;
    vkPipelineDepthStencilStateCreateInfo.back.compareOp = VK_COMPARE_OP_ALWAYS;
    vkPipelineDepthStencilStateCreateInfo.stencilTestEnable = VK_FALSE;
    vkPipelineDepthStencilStateCreateInfo.front = vkPipelineDepthStencilStateCreateInfo.back;
    
    
    
    // dynamic state
    
    // we dont have any dynamic state
    
    // multisample state
    
    VkPipelineMultisampleStateCreateInfo vkPipelineMultisampleStateCreateInfo;
    
    memset((void*)&vkPipelineMultisampleStateCreateInfo, 0, sizeof(VkPipelineMultisampleStateCreateInfo));
    
    
    vkPipelineMultisampleStateCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO;
    vkPipelineMultisampleStateCreateInfo.pNext = NULL;
    vkPipelineMultisampleStateCreateInfo.flags = 0;
    vkPipelineMultisampleStateCreateInfo.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT ;// specify nahi kela tar validation error yete
    
    // shader state
    
    VkPipelineShaderStageCreateInfo vkPipelineShaderStageCreateInfo_array[2];
    
    memset((void*) vkPipelineShaderStageCreateInfo_array, 0, sizeof(VkPipelineShaderStageCreateInfo) * _ARRAYSIZE(vkPipelineShaderStageCreateInfo_array));
    
    
    // vertex shader
    vkPipelineShaderStageCreateInfo_array[0].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    vkPipelineShaderStageCreateInfo_array[0].pNext = NULL;
    vkPipelineShaderStageCreateInfo_array[0].flags = 0;
    vkPipelineShaderStageCreateInfo_array[0].stage = VK_SHADER_STAGE_VERTEX_BIT;
    vkPipelineShaderStageCreateInfo_array[0].module = vkShaderModule_vertex_shader;
    vkPipelineShaderStageCreateInfo_array[0].pName = "main";
    vkPipelineShaderStageCreateInfo_array[0].pSpecializationInfo = NULL;
    
    
    // fragment shader
    vkPipelineShaderStageCreateInfo_array[1].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    vkPipelineShaderStageCreateInfo_array[1].pNext = NULL;
    vkPipelineShaderStageCreateInfo_array[1].flags = 0;
    vkPipelineShaderStageCreateInfo_array[1].stage = VK_SHADER_STAGE_FRAGMENT_BIT;
    vkPipelineShaderStageCreateInfo_array[1].module = vkShaderModule_fragment_shader;
    vkPipelineShaderStageCreateInfo_array[1].pName = "main";
    vkPipelineShaderStageCreateInfo_array[1].pSpecializationInfo = NULL;
    
    // tesellation stage
    
    // we dont have tessellation shader, so we can omit this
    
    // as pipeline are created from pipeline cache, we will create pipeline cache object
    
    VkPipelineCacheCreateInfo vkPipelineCacheCreateInfo;
    
    memset((void*)&vkPipelineCacheCreateInfo, 0, sizeof(VkPipelineCacheCreateInfo));
    
    vkPipelineCacheCreateInfo.sType = VK_STRUCTURE_TYPE_PIPELINE_CACHE_CREATE_INFO;
    vkPipelineCacheCreateInfo.pNext = NULL;
    vkPipelineCacheCreateInfo.flags = 0;
    
    VkPipelineCache vkPipelineCache = (VkPipelineCache)VK_NULL_HANDLE;
    
    vkResult = vkCreatePipelineCache(vkDevice, &vkPipelineCacheCreateInfo, NULL, &vkPipelineCache);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createPipeline() -->  vkCreatePipelineCache() is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createPipeline() -->  vkCreatePipelineCache()  is succeeded \n");
        
    }
    
    
    // create the actual graphics pipeline
    
    VkGraphicsPipelineCreateInfo vkGraphicsPipelineCreateInfo;
    
    memset((void*)&vkGraphicsPipelineCreateInfo, 0, sizeof(VkGraphicsPipelineCreateInfo));
    
    
    vkGraphicsPipelineCreateInfo.sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO;
    vkGraphicsPipelineCreateInfo.pNext = NULL;
    vkGraphicsPipelineCreateInfo.flags = 0;
    vkGraphicsPipelineCreateInfo.pVertexInputState = &vkPipelineVertexInputStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pInputAssemblyState = &vkPipelineInputAssemblyStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pRasterizationState = &vkPipelineRasterizationStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pColorBlendState = &vkPipelineColorBlendStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pViewportState = &vkPipelineViewportStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pDepthStencilState = &vkPipelineDepthStencilStateCreateInfo;
    vkGraphicsPipelineCreateInfo.pDynamicState = NULL;
    vkGraphicsPipelineCreateInfo.pMultisampleState = &vkPipelineMultisampleStateCreateInfo;
    vkGraphicsPipelineCreateInfo.stageCount = _ARRAYSIZE(vkPipelineShaderStageCreateInfo_array);
    vkGraphicsPipelineCreateInfo.pStages = vkPipelineShaderStageCreateInfo_array;        ///////////////
    vkGraphicsPipelineCreateInfo.pTessellationState = NULL;
    vkGraphicsPipelineCreateInfo.layout = vkPipelineLayout;
    vkGraphicsPipelineCreateInfo.renderPass = vkRenderPass;
    vkGraphicsPipelineCreateInfo.subpass = 0;
    vkGraphicsPipelineCreateInfo.basePipelineHandle = (VkPipeline)VK_NULL_HANDLE;
    vkGraphicsPipelineCreateInfo.basePipelineIndex = 0;
    
    // create the pipeline
    
    vkResult = vkCreateGraphicsPipelines(vkDevice, vkPipelineCache, 1, &vkGraphicsPipelineCreateInfo, NULL, &vkPipeline);
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createPipeline() -->  vkCreateGraphicsPipelines() is failed (%d)\n", vkResult);
        vkDestroyPipelineCache(vkDevice, vkPipelineCache, NULL);
        
        vkPipelineCache = (VkPipelineCache)VK_NULL_HANDLE;
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createPipeline() -->  vkCreateGraphicsPipelines()  is succeeded \n");
        
    }
    
    
    // we have done with pipeline cache, so destroy it
    
    vkDestroyPipelineCache(vkDevice, vkPipelineCache, NULL);
    
    vkPipelineCache = (VkPipelineCache)VK_NULL_HANDLE;
    
    return(vkResult);
    
    
}


// Framebuffer

-(VkResult) createFramebuffers
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    
    vkFramebuffer_array = (VkFramebuffer*)malloc(sizeof(VkFramebuffer)* swapchainImageCount);
    
    
    
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        VkImageView vkImageView_attachment_array[2];    // 2 array for color and depth
        
        memset((void *) vkImageView_attachment_array, 0, sizeof(VkImageView) * _ARRAYSIZE(vkImageView_attachment_array));
        
        VkFramebufferCreateInfo vkFramebufferCreateInfo;
        
        memset((void*)&vkFramebufferCreateInfo, 0, sizeof(VkFramebufferCreateInfo));
        
        vkFramebufferCreateInfo.sType = VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO;
        vkFramebufferCreateInfo.pNext = NULL;
        vkFramebufferCreateInfo.flags = 0;
        vkFramebufferCreateInfo.renderPass = vkRenderPass;
        vkFramebufferCreateInfo.attachmentCount = _ARRAYSIZE(vkImageView_attachment_array);
        vkFramebufferCreateInfo.pAttachments = vkImageView_attachment_array;
        vkFramebufferCreateInfo.width = vkExtent2D_Swapchain.width;
        vkFramebufferCreateInfo.height = vkExtent2D_Swapchain.height;
        vkFramebufferCreateInfo.layers = 1;
        
        
        vkImageView_attachment_array[0] = swapchainImageView_array[i];
        vkImageView_attachment_array[1] = vkImageView_depth;
        
        vkResult = vkCreateFramebuffer(vkDevice, &vkFramebufferCreateInfo, NULL, &vkFramebuffer_array[i]);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createFramebuffers() -->  vkAllocateCommandBuffers() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "createFramebuffers() -->  vkCreateFramebuffer() is succeeded for iteration (%d)\n", i);
            
        }
        
        
        
    }
    
    return(vkResult);
    
}


// Semaphores
-(VkResult) createSemaphores
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    VkSemaphoreCreateInfo vkSemaphoreCreateInfo;
    
    memset((void *)&vkSemaphoreCreateInfo, 0, sizeof(VkSemaphoreCreateInfo));
    
    vkSemaphoreCreateInfo.sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO;
    vkSemaphoreCreateInfo.pNext = NULL;
    vkSemaphoreCreateInfo.flags = 0;     // must be zero it is reserved
    
    vkResult = vkCreateSemaphore(vkDevice, &vkSemaphoreCreateInfo, NULL, &vkSemaphore_backbuffer);
    
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSemaphores() -->  vkCreateSemaphore() for vkSemaphore_backbuffer is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createSemaphores() -->  vkCreateSemaphore() for vkSemaphore_backbuffer is succeeded \n");
        
    }
    
    
    vkResult = vkCreateSemaphore(vkDevice, &vkSemaphoreCreateInfo, NULL, &vkSemaphore_renderComplete);
    
    
    if (vkResult != VK_SUCCESS)
    {
        
        fprintf(gpFILE, "createSemaphores() -->  vkCreateSemaphore() for vkSemaphore_renderComplete is failed (%d)\n", vkResult);
        return(vkResult);
    }
    else
    {
        
        fprintf(gpFILE, "createSemaphores() -->  vkCreateSemaphore() for vkSemaphore_renderComplete is succeeded \n");
        
    }
    
    return(vkResult);
}


// Fences
-(VkResult) createFences
{
    // variable
    VkResult vkResult = VK_SUCCESS;
    
    // code
    
    VkFenceCreateInfo vkFenceCreateInfo;
    
    memset((void*) &vkFenceCreateInfo, 0, sizeof(VkFenceCreateInfo));
    
    vkFenceCreateInfo.sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO;
    vkFenceCreateInfo.pNext = NULL;
    vkFenceCreateInfo.flags = VK_FENCE_CREATE_SIGNALED_BIT;
    
    vkFence_array = (VkFence*)malloc(sizeof(VkFence) * swapchainImageCount);
    
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        vkResult = vkCreateFence(vkDevice, &vkFenceCreateInfo, NULL, &vkFence_array[i]);
        
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "createFences() -->  vkCreateFence() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "createFences() -->  vkCreateFence() is succeeded for iteration (%d)\n", i);
            
        }
        
    }
    
    return(vkResult);
    
}

// build command buffer
-(VkResult) buildCommandBuffers
{
    // variable
    VkResult vkResult;
    
    
    // code per swapchain image
    for (uint32_t i = 0; i < swapchainImageCount; i++)
    {
        
        // Reset command buffers
        
        vkResult = vkResetCommandBuffer(vkCommandBuffer_array[i], 0);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkResetCommandBuffer() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkResetCommandBuffer() is succeeded for iteration (%d)\n", i);
            
        }
        
        VkCommandBufferBeginInfo vkCommandBufferBeginInfo;
        
        memset((void*)&vkCommandBufferBeginInfo, 0, sizeof(VkCommandBufferBeginInfo));
        vkCommandBufferBeginInfo.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
        vkCommandBufferBeginInfo.pNext = NULL;
        vkCommandBufferBeginInfo.flags = 0; // We will use only Primary Command buffer. We are not going to use this command buffer simultaneously beteen multiple thread
        
        vkResult = vkBeginCommandBuffer(vkCommandBuffer_array[i], &vkCommandBufferBeginInfo);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkBeginCommandBuffer() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkBeginCommandBuffer() is succeeded for iteration (%d)\n", i);
            
        }
        
        // set clear values
        
        VkClearValue vkClearValue_array[2];
        memset((void*)vkClearValue_array, 0, sizeof(VkClearValue));
        
        vkClearValue_array[0].color = vkClearColorValue;
        vkClearValue_array[1].depthStencil = vkClearDepthStencilValue;
        
        // RenderPass
        
        VkRenderPassBeginInfo vkRenderPassBeginInfo;
        
        memset((void*)&vkRenderPassBeginInfo, 0, sizeof(VkRenderPassBeginInfo));
        
        vkRenderPassBeginInfo.sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO;
        vkRenderPassBeginInfo.pNext = NULL;
        vkRenderPassBeginInfo.renderPass = vkRenderPass;
        vkRenderPassBeginInfo.framebuffer = vkFramebuffer_array[i];
        vkRenderPassBeginInfo.renderArea.offset.x = 0;
        vkRenderPassBeginInfo.renderArea.offset.y = 0;
        vkRenderPassBeginInfo.renderArea.extent.width = vkExtent2D_Swapchain.width;
        vkRenderPassBeginInfo.renderArea.extent.height = vkExtent2D_Swapchain.height;
        vkRenderPassBeginInfo.clearValueCount = _ARRAYSIZE(vkClearValue_array);
        vkRenderPassBeginInfo.pClearValues = vkClearValue_array;
        
        // begin the render pass
        
        vkCmdBeginRenderPass(vkCommandBuffer_array[i], &vkRenderPassBeginInfo, VK_SUBPASS_CONTENTS_INLINE);
        
        // bind with the pipeline
        vkCmdBindPipeline(vkCommandBuffer_array[i], VK_PIPELINE_BIND_POINT_GRAPHICS, vkPipeline);
        
        // bind our descriptor set to the pipeline
        vkCmdBindDescriptorSets(vkCommandBuffer_array[i], VK_PIPELINE_BIND_POINT_GRAPHICS, vkPipelineLayout, 0, 1, &vkDescriptorSet,0 , NULL);
        
        // bind with the vertex buffer
        VkDeviceSize vkDeviceSize_offset_array[1];
        memset((void*) vkDeviceSize_offset_array, 0, sizeof(VkDeviceSize));
        
        vkCmdBindVertexBuffers(vkCommandBuffer_array[i], 0, 1, &vertexData_position.vkBuffer, vkDeviceSize_offset_array);
        
        // bind with the vertex texcoord buffer
        VkDeviceSize vkDeviceSize_offset_texcoord[1];
        memset((void*) vkDeviceSize_offset_texcoord, 0, sizeof(VkDeviceSize));
        
        vkCmdBindVertexBuffers(vkCommandBuffer_array[i], 1, 1, &vertexData_texcoord.vkBuffer, vkDeviceSize_offset_texcoord);
        
        
        
        
        // here we should call vulkan drawing functions
        
        
        vkCmdDraw(vkCommandBuffer_array[i], 12, 1, 0, 0);
        
        // end render pass
        vkCmdEndRenderPass(vkCommandBuffer_array[i]);
        
        // end command buffer
        
        vkResult = vkEndCommandBuffer(vkCommandBuffer_array[i]);
        
        if (vkResult != VK_SUCCESS)
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkEndCommandBuffer() is failed for iteration (%d). (%d)\n", i, vkResult);
            return(vkResult);
        }
        else
        {
            
            fprintf(gpFILE, "buildCommandBuffers() -->  vkEndCommandBuffer() is succeeded for iteration (%d)\n", i);
            
        }
        
        
    }
    
    return(vkResult);
    
    
    
}




@end

// definition of global call back function

CVReturn displayLinkCallback( 					//12May2026_CHANGE_LOG
                             CVDisplayLinkRef myDisplayLink,
                             const CVTimeStamp *now,
                             const CVTimeStamp *outputTime,
                             CVOptionFlags flagsIn, 
                             CVOptionFlags *flagsOut, 
                             void * renderer)
{
    // code
    
    CVReturn result = [(View *)renderer getFrameForTime : outputTime];
    
    return(result);
    
}


// call back function

VKAPI_ATTR VkBool32 VKAPI_CALL debugReportCallback(VkDebugReportFlagsEXT vkDebugReportFlagsEXT,
 VkDebugReportObjectTypeEXT vkDebugReportObjectTypeEXT,
 uint64_t object,
 size_t location,
 int32_t messageCode,
 const char* pLayerPrefix,
 const char* pMessage,
 void* pUserData)

{
    // code
    
    fprintf(gpFILE, "NDC_Validation : debugReportCallback() --> %s (%d) = %s \n", pLayerPrefix, messageCode, pMessage);
    
    return(VK_FALSE);
    
}




