// SPDX-License-Identifier: GPL-2.0-or-later
/*
 * pdx245-haptic-try - play entries of the vibration chip's wave table by
 * number (Sony Xperia 1 VI, pdx245; Sony's cs40l2x driver, input device
 * "cs40l25_input").
 *
 * The chip (Cirrus Logic CS40L25A) holds a table of ready-made vibrations:
 * entry 0 is a continuous buzz, the others are short shaped taps and
 * clicks. This program plays chosen entries once each, so they can be
 * felt and compared. It uses the kernel's standard force-feedback
 * interface: a "custom" periodic effect whose second data word is the
 * entry number, which is how Sony's driver selects an entry.
 *
 * Build:  gcc -O2 -Wall -o pdx245-haptic-try pdx245-haptic-try.c
 * Use:    pdx245-haptic-try 2 9 10 13     each entry once, 2 s apart
 *         pdx245-haptic-try -g 3 1-22     a range, 3 s apart
 *
 * Run as the ordinary user (alarm); feedbackd's device rule gives that
 * user access. It changes nothing lasting: each effect is removed again
 * after it has played.
 */
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>

#define DEV_NAME "cs40l25_input"

static int open_device(void)
{
	char path[64], name[64];
	int i, fd;
	FILE *f;

	for (i = 0; i < 64; i++) {
		snprintf(path, sizeof(path),
			 "/sys/class/input/event%d/device/name", i);
		f = fopen(path, "r");
		if (!f)
			continue;
		if (!fgets(name, sizeof(name), f))
			name[0] = '\0';
		fclose(f);
		name[strcspn(name, "\n")] = '\0';
		if (strcmp(name, DEV_NAME))
			continue;

		snprintf(path, sizeof(path), "/dev/input/event%d", i);
		fd = open(path, O_RDWR);
		if (fd < 0) {
			fprintf(stderr, "Cannot open %s: %s\n", path,
				strerror(errno));
			return -1;
		}
		printf("Device: %s (%s)\n", path, DEV_NAME);
		return fd;
	}

	fprintf(stderr, "No input device named %s\n", DEV_NAME);
	return -1;
}

static int play_entry(int fd, int entry, int gap_s)
{
	__s16 data[2] = { 0, (__s16)entry };
	struct ff_effect effect;
	struct input_event play;

	memset(&effect, 0, sizeof(effect));
	effect.type = FF_PERIODIC;
	effect.id = -1;
	effect.u.periodic.waveform = FF_CUSTOM;
	effect.u.periodic.custom_len = 2;
	effect.u.periodic.custom_data = data;

	if (ioctl(fd, EVIOCSFF, &effect) < 0) {
		printf("entry %2d: refused (%s)\n", entry, strerror(errno));
		return -1;
	}

	memset(&play, 0, sizeof(play));
	play.type = EV_FF;
	play.code = effect.id;
	play.value = 1;

	printf("entry %2d: playing\n", entry);
	fflush(stdout);
	if (write(fd, &play, sizeof(play)) != sizeof(play))
		printf("entry %2d: could not start (%s)\n", entry,
		       strerror(errno));

	sleep(gap_s);

	if (ioctl(fd, EVIOCRMFF, effect.id) < 0)
		printf("entry %2d: could not remove the effect (%s)\n", entry,
		       strerror(errno));
	return 0;
}

int main(int argc, char **argv)
{
	int gap_s = 2, fd, i, first, last, n;

	i = 1;
	if (argc > 2 && !strcmp(argv[1], "-g")) {
		gap_s = atoi(argv[2]);
		if (gap_s < 1 || gap_s > 30) {
			fprintf(stderr, "Gap must be 1 to 30 seconds\n");
			return 1;
		}
		i = 3;
	}

	if (i >= argc) {
		fprintf(stderr,
			"Use: %s [-g seconds] entry|first-last ...\n"
			"Entry 0 is the continuous buzz and is not played here.\n",
			argv[0]);
		return 1;
	}

	fd = open_device();
	if (fd < 0)
		return 1;

	for (; i < argc; i++) {
		n = sscanf(argv[i], "%d-%d", &first, &last);
		if (n == 1)
			last = first;
		if (n < 1 || first < 1 || last < first || last > 127) {
			fprintf(stderr, "Skipping \"%s\": entries are 1 to 127\n",
				argv[i]);
			continue;
		}
		for (n = first; n <= last; n++)
			play_entry(fd, n, gap_s);
	}

	close(fd);
	return 0;
}
