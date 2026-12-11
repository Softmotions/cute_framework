// Cute Framework Android demo.
//
// Built by samples/android/Autark into libmain.so for the active ABI; the Gradle
// project in this directory packages it (together with libSDL3.so) into an APK
// whose activity is SDL3's SDLActivity.

#include <cute.h>

#include <math.h>
#include <stdio.h>

#ifdef __ANDROID__
#	include <android/log.h>
#	define DEMO_LOG(...) __android_log_print(ANDROID_LOG_INFO, "cf-demo", __VA_ARGS__)
#else
#	define DEMO_LOG(...) do { printf(__VA_ARGS__); printf("\n"); } while (0)
#endif

int main(int argc, char* argv[])
{
	CF_Result result = cf_make_app("Cute Framework Android demo", 0, 0, 0, 640, 480, CF_APP_OPTIONS_WINDOW_POS_CENTERED_BIT, argv[0]);
	if (cf_is_error(result)) {
		fprintf(stderr, "[cf-demo] cf_make_app failed: %s\n", result.details ? result.details : "no details");
		fflush(stderr);
		return 1;
	}
	DEMO_LOG("backend: %s", cf_backend_type_to_string(cf_query_backend()));

	int frames = 0;
	while (cf_app_is_running()) {
		cf_app_update(NULL);
		cf_clear_color(0.04f, 0.05f, 0.10f, 1.0f);

		float t = CF_SECONDS;
		float radius = 90.0f + sinf(t * 1.5f) * 30.0f;
		cf_draw_push_color(cf_make_color_rgb(235, 164, 139));
		cf_draw_circle2(cf_v2(0, 0), radius, 3.0f);
		cf_draw_pop_color();

		float half = 40.0f + fabsf(sinf(t)) * 40.0f;
		cf_draw_push_color(cf_make_color_rgb(120, 200, 255));
		cf_draw_quad_fill(cf_make_aabb(cf_v2(-half, -half), cf_v2(half, half)), 6.0f);
		cf_draw_pop_color();

		cf_app_draw_onto_screen(true);

		if (++frames % 120 == 0) DEMO_LOG("frame %d, window %dx%d", frames, cf_app_get_width(), cf_app_get_height());
	}

	cf_destroy_app();
	return 0;
}

