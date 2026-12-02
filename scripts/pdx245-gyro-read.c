/* pdx245-gyro-read.c - read the gyroscope through iio-sensor-proxy
 * (Sony Xperia 1 VI, pdx245).
 *
 * Authors: Störm (spoorun) assisted by Claude, 22 November 2026.
 * Source for the interface: our iio-sensor-proxy patch 0006
 * (0006-iio-sensor-proxy-expose-the-SSC-gyroscope.patch, from the OnePlus
 * Pad 2 Pro port), which adds to net.hadess.SensorProxy the property
 * HasGyroscope, the properties AngularVelocityX, Y and Z, and the calls
 * ClaimGyroscope and ReleaseGyroscope.
 *
 * What it does: asks iio-sensor-proxy whether it has a gyroscope, claims
 * it, prints the three values twice a second for 12 seconds, and releases
 * it. The values are only updated while a program holds the claim, and
 * the claim ends when that program leaves the bus, so the claim and the
 * readings have to come from one program; that is why this is not a
 * busctl one-liner.
 *
 * What it changes: nothing that lasts. While it runs, the gyroscope is
 * switched on through the sensor core; it is released at the end.
 * Files written: none (the script that runs it saves the output).
 */
#include <gio/gio.h>
#include <stdio.h>

#define BUS  "net.hadess.SensorProxy"
#define PATH "/net/hadess/SensorProxy"

static GVariant *get_prop(GDBusConnection *c, const char *name, GError **err)
{
	GVariant *r, *v = NULL;

	r = g_dbus_connection_call_sync(c, BUS, PATH,
					"org.freedesktop.DBus.Properties", "Get",
					g_variant_new("(ss)", BUS, name),
					G_VARIANT_TYPE("(v)"),
					G_DBUS_CALL_FLAGS_NONE, 3000, NULL, err);
	if (!r)
		return NULL;
	g_variant_get(r, "(v)", &v);
	g_variant_unref(r);
	return v;
}

static int call(GDBusConnection *c, const char *method, GError **err)
{
	GVariant *r = g_dbus_connection_call_sync(c, BUS, PATH, BUS, method,
						  NULL, NULL,
						  G_DBUS_CALL_FLAGS_NONE, 10000,
						  NULL, err);
	if (!r)
		return -1;
	g_variant_unref(r);
	return 0;
}

int main(void)
{
	g_autoptr(GError) err = NULL;
	g_autoptr(GDBusConnection) c = NULL;
	static const char *axis[] = { "AngularVelocityX", "AngularVelocityY",
				      "AngularVelocityZ" };
	GVariant *v;
	int i, a;

	c = g_bus_get_sync(G_BUS_TYPE_SYSTEM, NULL, &err);
	if (!c) {
		printf("cannot reach the system bus: %s\n", err->message);
		return 1;
	}
	v = get_prop(c, "HasGyroscope", &err);
	if (!v) {
		printf("HasGyroscope cannot be read: %s\n", err->message);
		return 1;
	}
	printf("HasGyroscope: %s\n", g_variant_get_boolean(v) ? "true" : "false");
	if (!g_variant_get_boolean(v)) {
		g_variant_unref(v);
		printf("iio-sensor-proxy has no gyroscope; nothing claimed\n");
		return 1;
	}
	g_variant_unref(v);

	if (call(c, "ClaimGyroscope", &err) < 0) {
		printf("ClaimGyroscope was refused: %s\n", err->message);
		return 1;
	}
	printf("claimed; values in the unit iio-sensor-proxy gives (libssc reports rad/s)\n");
	printf("%6s %12s %12s %12s\n", "time", "X", "Y", "Z");
	for (i = 0; i <= 24; i++) {
		double val[3] = { 0, 0, 0 };

		for (a = 0; a < 3; a++) {
			g_clear_error(&err);
			v = get_prop(c, axis[a], &err);
			if (!v) {
				printf("%s cannot be read: %s\n", axis[a], err->message);
				g_clear_error(&err);
				call(c, "ReleaseGyroscope", NULL);
				return 1;
			}
			val[a] = g_variant_get_double(v);
			g_variant_unref(v);
		}
		printf("%5.1fs %12.5f %12.5f %12.5f\n", i * 0.5, val[0], val[1], val[2]);
		fflush(stdout);
		g_usleep(500000);
	}
	g_clear_error(&err);
	if (call(c, "ReleaseGyroscope", &err) < 0)
		printf("ReleaseGyroscope failed: %s\n", err->message);
	else
		printf("released\n");
	return 0;
}
