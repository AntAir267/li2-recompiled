/* Tests: values logged as the game runs, and Pepper put somewhere.

   LI2_WATCH=<hex address>[:f|:i|:b][@<hex offset from the dword at the address>],... : those values
   logged every LI2_WATCH_EVERY frames (60) with the game clock's time (a frame-rate fix: the same
   change a second at any rate).
   LI2_WARP=<x>/<y>/<z>@<frame>,... : Pepper (the object at 0x9ccb10, its place at +0x3c) moved there
   once, on that frame; <name>+<n>@<frame> : n beside the area's object of that name (4 letters).
   LI2_TRACK=<frames> : every so many frames, the place of every object of the area that has moved
   since the last time (who walks, and who has stopped).
   LI2_OBJECTS=<frame> : that frame, every object of the area logged (0x975e54, 0x68 bytes each, their
   count at 0x975e50): offset in the table, name, place, flags (+0x60), distance (+0x5c -> +0x18), and
   its behaviours (+0x5c -> the first, +0x10 the next; the mask of the active ones at +8): the code
   (its table's first entry), the flag it waits for with mask and value, * if active. */
#include "runtime.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PEPPER 0x9ccb10u

static void warp(void)
{
    static int n = -1;
    static struct { float x, y, z; unsigned long frame; char name[5]; } w[32];
    if (n < 0) {
        n = 0;
        for (const char *p = getenv("LI2_WARP"); p && *p && n < 32; p = strchr(p, ','), p = p ? p + 1 : p)
            if (sscanf(p, "%f/%f/%f@%lu", &w[n].x, &w[n].y, &w[n].z, &w[n].frame) == 4 ||
                sscanf(p, "%4[A-Z0-9]+%f@%lu", w[n].name, &w[n].x, &w[n].frame) == 3)
                n++;
    }
    for (int i = 0; i < n; i++)
        if (w[i].frame == frame_count && R32(PEPPER)) {
            uint32_t o = R32(PEPPER) + 0x3c;
            if (w[i].name[0])
                for (uint32_t k = 0, t = R32(0x975e54u); k < R32(0x975e50u); k++, t += 0x68)
                    if (R8(t) == (uint8_t)w[i].name[0] && R8(t + 1) == (uint8_t)w[i].name[1] &&
                        R8(t + 2) == (uint8_t)w[i].name[2] && R8(t + 3) == (uint8_t)w[i].name[3]) {
                        w[i].x += RF32(t + 0x3c), w[i].y = RF32(t + 0x40) + 0.2f, w[i].z = RF32(t + 0x44);
                        break;
                    }
            WF32(o, w[i].x), WF32(o + 4, w[i].y), WF32(o + 8, w[i].z);
            LOG(LOG_ALWAYS, "warp: Pepper at %.2f %.2f %.2f", (double)w[i].x, (double)w[i].y, (double)w[i].z);
        }
}

static void track(void)
{
    static long every = -1;
    static float last[1024][3];
    if (every < 0)
        every = getenv("LI2_TRACK") ? atol(getenv("LI2_TRACK")) : 0;
    if (every <= 0 || frame_count % (unsigned long)every)
        return;
    for (uint32_t i = 0, o = R32(0x975e54u); o && i < R32(0x975e50u) && i < 1024; i++, o += 0x68) {
        float p[3] = {RF32(o + 0x3c), RF32(o + 0x40), RF32(o + 0x44)};
        char name[13] = "";
        for (int k = 0; k < 12 && R8(o + k) > 32 && R8(o + k) < 127; k++)
            name[k] = (char)R8(o + k);
        if (fabsf(p[0] - last[i][0]) + fabsf(p[1] - last[i][1]) + fabsf(p[2] - last[i][2]) > 0.02f)
            LOG(LOG_ALWAYS, "track: %lu %x %s %.2f %.2f %.2f", frame_count, i * 0x68, name, (double)p[0], (double)p[1], (double)p[2]);
        memcpy(last[i], p, sizeof p);
    }
}

void watch_frame(void)
{
    track();
    static int n = -1, every = 60;
    static struct { uint32_t a, off; int ind; char t; } w[24];
    warp();
    static long objects = -1;
    if (objects < 0)
        objects = getenv("LI2_OBJECTS") ? atol(getenv("LI2_OBJECTS")) : 0;
    if (objects && frame_count == (unsigned long)objects)
        for (uint32_t i = 0, t = R32(0x975e54u); i < R32(0x975e50u); i++) {
            uint32_t o = t + i * 0x68;
            char name[13] = "";
            for (int k = 0; k < 12 && R8(o + k); k++)
                name[k] = R8(o + k) >= 32 && R8(o + k) < 127 ? (char)R8(o + k) : '?';
            char beh[512] = "";
            uint32_t h = R32(o + 0x5c), b = h ? R32(h) : 0, bit = 1;
            for (int k = 0; b && strlen(beh) < sizeof beh - 48; b = R32(b + 0x10), bit <<= 1, k++)
                snprintf(beh + strlen(beh), 48, " %s%x(%x&%x=%x)", R32(h + 8) & bit ? "*" : "",
                    R32(b + 4) ? R32(R32(b + 4)) : 0, R32(b), R32(b + 0xc) & 0xffff, R32(b + 0xc) >> 16);
            LOG(LOG_ALWAYS, "object: %05x %-12s %9.2f %9.2f %9.2f flags %04x dist %.2f%s", i * 0x68, name,
                (double)RF32(o + 0x3c), (double)RF32(o + 0x40), (double)RF32(o + 0x44), R32(o + 0x60) & 0xffff,
                h ? (double)RF32(h + 0x18) : -1.0, beh);
        }
    if (n < 0) {
        n = 0;
        const char *e = getenv("LI2_WATCH"), *ev = getenv("LI2_WATCH_EVERY");
        if (ev && atoi(ev) > 0)
            every = atoi(ev);
        char tmp[512];
        snprintf(tmp, sizeof tmp, "%s", e ? e : "");
        for (char *t = strtok(tmp, ","); t && n < 24; t = strtok(NULL, ",")) {
            char *at = strchr(t, '@'), *col = strchr(t, ':');
            w[n].ind = at != NULL;
            w[n].off = at ? (uint32_t)strtoul(at + 1, NULL, 16) : 0;
            w[n].t = col ? col[1] : 'f';
            w[n++].a = (uint32_t)strtoul(t, NULL, 16);
        }
    }
    if (n <= 0 || frame_count % (unsigned long)every)
        return;
    char line[1024];
    int k = snprintf(line, sizeof line, "watch: frame %lu", frame_count);
    for (int i = 0; i < n && k < (int)sizeof line - 40; i++) {
        uint32_t a = w[i].ind ? (R32(w[i].a) ? R32(w[i].a) + w[i].off : 0) : w[i].a;
        if (!a)
            k += snprintf(line + k, sizeof line - (size_t)k, " -");
        else if (w[i].t == 'i')
            k += snprintf(line + k, sizeof line - (size_t)k, " %d", (int)R32(a));
        else if (w[i].t == 'b')
            k += snprintf(line + k, sizeof line - (size_t)k, " %u", R8(a));
        else
            k += snprintf(line + k, sizeof line - (size_t)k, " %.4f", (double)RF32(a));
    }
    LOG(LOG_ALWAYS, "%s", line);
}
