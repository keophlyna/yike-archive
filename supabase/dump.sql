-- Archive dump made 2026-12-03 07:34 UTC
-- Your schemas, tables, functions, policies, triggers, grants and rows, plus storage bucket settings and policies.
-- No user accounts, no keys, no photo files. Email columns are replaced with placeholders.
begin;
set local check_function_bodies = off;
set local search_path = public,
    extensions;
create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;
CREATE OR REPLACE FUNCTION public.has_only_letters_numbers_spaces(input_text text) RETURNS boolean LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE STRICT AS $function$
DECLARE char_index integer;
codepoint integer;
allowed_ranges int4range [] := ARRAY [
    int4range(48, 58, '[)'),
    int4range(65, 91, '[)'),
    int4range(97, 123, '[)'),
    int4range(170, 171, '[)'),
    int4range(178, 180, '[)'),
    int4range(181, 182, '[)'),
    int4range(185, 187, '[)'),
    int4range(188, 191, '[)'),
    int4range(192, 215, '[)'),
    int4range(216, 247, '[)'),
    int4range(248, 706, '[)'),
    int4range(710, 722, '[)'),
    int4range(736, 741, '[)'),
    int4range(748, 749, '[)'),
    int4range(750, 751, '[)'),
    int4range(768, 885, '[)'),
    int4range(886, 888, '[)'),
    int4range(890, 894, '[)'),
    int4range(895, 896, '[)'),
    int4range(902, 903, '[)'),
    int4range(904, 907, '[)'),
    int4range(908, 909, '[)'),
    int4range(910, 930, '[)'),
    int4range(931, 1014, '[)'),
    int4range(1015, 1154, '[)'),
    int4range(1155, 1328, '[)'),
    int4range(1329, 1367, '[)'),
    int4range(1369, 1370, '[)'),
    int4range(1376, 1417, '[)'),
    int4range(1425, 1470, '[)'),
    int4range(1471, 1472, '[)'),
    int4range(1473, 1475, '[)'),
    int4range(1476, 1478, '[)'),
    int4range(1479, 1480, '[)'),
    int4range(1488, 1515, '[)'),
    int4range(1519, 1523, '[)'),
    int4range(1552, 1563, '[)'),
    int4range(1568, 1642, '[)'),
    int4range(1646, 1748, '[)'),
    int4range(1749, 1757, '[)'),
    int4range(1759, 1769, '[)'),
    int4range(1770, 1789, '[)'),
    int4range(1791, 1792, '[)'),
    int4range(1808, 1867, '[)'),
    int4range(1869, 1970, '[)'),
    int4range(1984, 2038, '[)'),
    int4range(2042, 2043, '[)'),
    int4range(2045, 2046, '[)'),
    int4range(2048, 2094, '[)'),
    int4range(2112, 2140, '[)'),
    int4range(2144, 2155, '[)'),
    int4range(2160, 2184, '[)'),
    int4range(2185, 2191, '[)'),
    int4range(2200, 2274, '[)'),
    int4range(2275, 2404, '[)'),
    int4range(2406, 2416, '[)'),
    int4range(2417, 2436, '[)'),
    int4range(2437, 2445, '[)'),
    int4range(2447, 2449, '[)'),
    int4range(2451, 2473, '[)'),
    int4range(2474, 2481, '[)'),
    int4range(2482, 2483, '[)'),
    int4range(2486, 2490, '[)'),
    int4range(2492, 2501, '[)'),
    int4range(2503, 2505, '[)'),
    int4range(2507, 2511, '[)'),
    int4range(2519, 2520, '[)'),
    int4range(2524, 2526, '[)'),
    int4range(2527, 2532, '[)'),
    int4range(2534, 2546, '[)'),
    int4range(2548, 2554, '[)'),
    int4range(2556, 2557, '[)'),
    int4range(2558, 2559, '[)'),
    int4range(2561, 2564, '[)'),
    int4range(2565, 2571, '[)'),
    int4range(2575, 2577, '[)'),
    int4range(2579, 2601, '[)'),
    int4range(2602, 2609, '[)'),
    int4range(2610, 2612, '[)'),
    int4range(2613, 2615, '[)'),
    int4range(2616, 2618, '[)'),
    int4range(2620, 2621, '[)'),
    int4range(2622, 2627, '[)'),
    int4range(2631, 2633, '[)'),
    int4range(2635, 2638, '[)'),
    int4range(2641, 2642, '[)'),
    int4range(2649, 2653, '[)'),
    int4range(2654, 2655, '[)'),
    int4range(2662, 2678, '[)'),
    int4range(2689, 2692, '[)'),
    int4range(2693, 2702, '[)'),
    int4range(2703, 2706, '[)'),
    int4range(2707, 2729, '[)'),
    int4range(2730, 2737, '[)'),
    int4range(2738, 2740, '[)'),
    int4range(2741, 2746, '[)'),
    int4range(2748, 2758, '[)'),
    int4range(2759, 2762, '[)'),
    int4range(2763, 2766, '[)'),
    int4range(2768, 2769, '[)'),
    int4range(2784, 2788, '[)'),
    int4range(2790, 2800, '[)'),
    int4range(2809, 2816, '[)'),
    int4range(2817, 2820, '[)'),
    int4range(2821, 2829, '[)'),
    int4range(2831, 2833, '[)'),
    int4range(2835, 2857, '[)'),
    int4range(2858, 2865, '[)'),
    int4range(2866, 2868, '[)'),
    int4range(2869, 2874, '[)'),
    int4range(2876, 2885, '[)'),
    int4range(2887, 2889, '[)'),
    int4range(2891, 2894, '[)'),
    int4range(2901, 2904, '[)'),
    int4range(2908, 2910, '[)'),
    int4range(2911, 2916, '[)'),
    int4range(2918, 2928, '[)'),
    int4range(2929, 2936, '[)'),
    int4range(2946, 2948, '[)'),
    int4range(2949, 2955, '[)'),
    int4range(2958, 2961, '[)'),
    int4range(2962, 2966, '[)'),
    int4range(2969, 2971, '[)'),
    int4range(2972, 2973, '[)'),
    int4range(2974, 2976, '[)'),
    int4range(2979, 2981, '[)'),
    int4range(2984, 2987, '[)'),
    int4range(2990, 3002, '[)'),
    int4range(3006, 3011, '[)'),
    int4range(3014, 3017, '[)'),
    int4range(3018, 3022, '[)'),
    int4range(3024, 3025, '[)'),
    int4range(3031, 3032, '[)'),
    int4range(3046, 3059, '[)'),
    int4range(3072, 3085, '[)'),
    int4range(3086, 3089, '[)'),
    int4range(3090, 3113, '[)'),
    int4range(3114, 3130, '[)'),
    int4range(3132, 3141, '[)'),
    int4range(3142, 3145, '[)'),
    int4range(3146, 3150, '[)'),
    int4range(3157, 3159, '[)'),
    int4range(3160, 3163, '[)'),
    int4range(3165, 3166, '[)'),
    int4range(3168, 3172, '[)'),
    int4range(3174, 3184, '[)'),
    int4range(3192, 3199, '[)'),
    int4range(3200, 3204, '[)'),
    int4range(3205, 3213, '[)'),
    int4range(3214, 3217, '[)'),
    int4range(3218, 3241, '[)'),
    int4range(3242, 3252, '[)'),
    int4range(3253, 3258, '[)'),
    int4range(3260, 3269, '[)'),
    int4range(3270, 3273, '[)'),
    int4range(3274, 3278, '[)'),
    int4range(3285, 3287, '[)'),
    int4range(3293, 3295, '[)'),
    int4range(3296, 3300, '[)'),
    int4range(3302, 3312, '[)'),
    int4range(3313, 3315, '[)'),
    int4range(3328, 3341, '[)'),
    int4range(3342, 3345, '[)'),
    int4range(3346, 3397, '[)'),
    int4range(3398, 3401, '[)'),
    int4range(3402, 3407, '[)'),
    int4range(3412, 3428, '[)'),
    int4range(3430, 3449, '[)'),
    int4range(3450, 3456, '[)'),
    int4range(3457, 3460, '[)'),
    int4range(3461, 3479, '[)'),
    int4range(3482, 3506, '[)'),
    int4range(3507, 3516, '[)'),
    int4range(3517, 3518, '[)'),
    int4range(3520, 3527, '[)'),
    int4range(3530, 3531, '[)'),
    int4range(3535, 3541, '[)'),
    int4range(3542, 3543, '[)'),
    int4range(3544, 3552, '[)'),
    int4range(3558, 3568, '[)'),
    int4range(3570, 3572, '[)'),
    int4range(3585, 3643, '[)'),
    int4range(3648, 3663, '[)'),
    int4range(3664, 3674, '[)'),
    int4range(3713, 3715, '[)'),
    int4range(3716, 3717, '[)'),
    int4range(3718, 3723, '[)'),
    int4range(3724, 3748, '[)'),
    int4range(3749, 3750, '[)'),
    int4range(3751, 3774, '[)'),
    int4range(3776, 3781, '[)'),
    int4range(3782, 3783, '[)'),
    int4range(3784, 3790, '[)'),
    int4range(3792, 3802, '[)'),
    int4range(3804, 3808, '[)'),
    int4range(3840, 3841, '[)'),
    int4range(3864, 3866, '[)'),
    int4range(3872, 3892, '[)'),
    int4range(3893, 3894, '[)'),
    int4range(3895, 3896, '[)'),
    int4range(3897, 3898, '[)'),
    int4range(3902, 3912, '[)'),
    int4range(3913, 3949, '[)'),
    int4range(3953, 3973, '[)'),
    int4range(3974, 3992, '[)'),
    int4range(3993, 4029, '[)'),
    int4range(4038, 4039, '[)'),
    int4range(4096, 4170, '[)'),
    int4range(4176, 4254, '[)'),
    int4range(4256, 4294, '[)'),
    int4range(4295, 4296, '[)'),
    int4range(4301, 4302, '[)'),
    int4range(4304, 4347, '[)'),
    int4range(4348, 4681, '[)'),
    int4range(4682, 4686, '[)'),
    int4range(4688, 4695, '[)'),
    int4range(4696, 4697, '[)'),
    int4range(4698, 4702, '[)'),
    int4range(4704, 4745, '[)'),
    int4range(4746, 4750, '[)'),
    int4range(4752, 4785, '[)'),
    int4range(4786, 4790, '[)'),
    int4range(4792, 4799, '[)'),
    int4range(4800, 4801, '[)'),
    int4range(4802, 4806, '[)'),
    int4range(4808, 4823, '[)'),
    int4range(4824, 4881, '[)'),
    int4range(4882, 4886, '[)'),
    int4range(4888, 4955, '[)'),
    int4range(4957, 4960, '[)'),
    int4range(4969, 4989, '[)'),
    int4range(4992, 5008, '[)'),
    int4range(5024, 5110, '[)'),
    int4range(5112, 5118, '[)'),
    int4range(5121, 5741, '[)'),
    int4range(5743, 5760, '[)'),
    int4range(5761, 5787, '[)'),
    int4range(5792, 5867, '[)'),
    int4range(5870, 5881, '[)'),
    int4range(5888, 5910, '[)'),
    int4range(5919, 5941, '[)'),
    int4range(5952, 5972, '[)'),
    int4range(5984, 5997, '[)'),
    int4range(5998, 6001, '[)'),
    int4range(6002, 6004, '[)'),
    int4range(6016, 6100, '[)'),
    int4range(6103, 6104, '[)'),
    int4range(6108, 6110, '[)'),
    int4range(6112, 6122, '[)'),
    int4range(6128, 6138, '[)'),
    int4range(6155, 6158, '[)'),
    int4range(6159, 6170, '[)'),
    int4range(6176, 6265, '[)'),
    int4range(6272, 6315, '[)'),
    int4range(6320, 6390, '[)'),
    int4range(6400, 6431, '[)'),
    int4range(6432, 6444, '[)'),
    int4range(6448, 6460, '[)'),
    int4range(6470, 6510, '[)'),
    int4range(6512, 6517, '[)'),
    int4range(6528, 6572, '[)'),
    int4range(6576, 6602, '[)'),
    int4range(6608, 6619, '[)'),
    int4range(6656, 6684, '[)'),
    int4range(6688, 6751, '[)'),
    int4range(6752, 6781, '[)'),
    int4range(6783, 6794, '[)'),
    int4range(6800, 6810, '[)'),
    int4range(6823, 6824, '[)'),
    int4range(6832, 6863, '[)'),
    int4range(6912, 6989, '[)'),
    int4range(6992, 7002, '[)'),
    int4range(7019, 7028, '[)'),
    int4range(7040, 7156, '[)'),
    int4range(7168, 7224, '[)'),
    int4range(7232, 7242, '[)'),
    int4range(7245, 7294, '[)'),
    int4range(7296, 7305, '[)'),
    int4range(7312, 7355, '[)'),
    int4range(7357, 7360, '[)'),
    int4range(7376, 7379, '[)'),
    int4range(7380, 7419, '[)'),
    int4range(7424, 7958, '[)'),
    int4range(7960, 7966, '[)'),
    int4range(7968, 8006, '[)'),
    int4range(8008, 8014, '[)'),
    int4range(8016, 8024, '[)'),
    int4range(8025, 8026, '[)'),
    int4range(8027, 8028, '[)'),
    int4range(8029, 8030, '[)'),
    int4range(8031, 8062, '[)'),
    int4range(8064, 8117, '[)'),
    int4range(8118, 8125, '[)'),
    int4range(8126, 8127, '[)'),
    int4range(8130, 8133, '[)'),
    int4range(8134, 8141, '[)'),
    int4range(8144, 8148, '[)'),
    int4range(8150, 8156, '[)'),
    int4range(8160, 8173, '[)'),
    int4range(8178, 8181, '[)'),
    int4range(8182, 8189, '[)'),
    int4range(8304, 8306, '[)'),
    int4range(8308, 8314, '[)'),
    int4range(8319, 8330, '[)'),
    int4range(8336, 8349, '[)'),
    int4range(8400, 8433, '[)'),
    int4range(8450, 8451, '[)'),
    int4range(8455, 8456, '[)'),
    int4range(8458, 8468, '[)'),
    int4range(8469, 8470, '[)'),
    int4range(8473, 8478, '[)'),
    int4range(8484, 8485, '[)'),
    int4range(8486, 8487, '[)'),
    int4range(8488, 8489, '[)'),
    int4range(8490, 8494, '[)'),
    int4range(8495, 8506, '[)'),
    int4range(8508, 8512, '[)'),
    int4range(8517, 8522, '[)'),
    int4range(8526, 8527, '[)'),
    int4range(8528, 8586, '[)'),
    int4range(9312, 9372, '[)'),
    int4range(9450, 9472, '[)'),
    int4range(10102, 10132, '[)'),
    int4range(11264, 11493, '[)'),
    int4range(11499, 11508, '[)'),
    int4range(11517, 11518, '[)'),
    int4range(11520, 11558, '[)'),
    int4range(11559, 11560, '[)'),
    int4range(11565, 11566, '[)'),
    int4range(11568, 11624, '[)'),
    int4range(11631, 11632, '[)'),
    int4range(11647, 11671, '[)'),
    int4range(11680, 11687, '[)'),
    int4range(11688, 11695, '[)'),
    int4range(11696, 11703, '[)'),
    int4range(11704, 11711, '[)'),
    int4range(11712, 11719, '[)'),
    int4range(11720, 11727, '[)'),
    int4range(11728, 11735, '[)'),
    int4range(11736, 11743, '[)'),
    int4range(11744, 11776, '[)'),
    int4range(11823, 11824, '[)'),
    int4range(12293, 12296, '[)'),
    int4range(12321, 12336, '[)'),
    int4range(12337, 12342, '[)'),
    int4range(12344, 12349, '[)'),
    int4range(12353, 12439, '[)'),
    int4range(12441, 12443, '[)'),
    int4range(12445, 12448, '[)'),
    int4range(12449, 12539, '[)'),
    int4range(12540, 12544, '[)'),
    int4range(12549, 12592, '[)'),
    int4range(12593, 12687, '[)'),
    int4range(12690, 12694, '[)'),
    int4range(12704, 12736, '[)'),
    int4range(12784, 12800, '[)'),
    int4range(12832, 12842, '[)'),
    int4range(12872, 12880, '[)'),
    int4range(12881, 12896, '[)'),
    int4range(12928, 12938, '[)'),
    int4range(12977, 12992, '[)'),
    int4range(13312, 19904, '[)'),
    int4range(19968, 42125, '[)'),
    int4range(42192, 42238, '[)'),
    int4range(42240, 42509, '[)'),
    int4range(42512, 42540, '[)'),
    int4range(42560, 42611, '[)'),
    int4range(42612, 42622, '[)'),
    int4range(42623, 42738, '[)'),
    int4range(42775, 42784, '[)'),
    int4range(42786, 42889, '[)'),
    int4range(42891, 42955, '[)'),
    int4range(42960, 42962, '[)'),
    int4range(42963, 42964, '[)'),
    int4range(42965, 42970, '[)'),
    int4range(42994, 43048, '[)'),
    int4range(43052, 43053, '[)'),
    int4range(43056, 43062, '[)'),
    int4range(43072, 43124, '[)'),
    int4range(43136, 43206, '[)'),
    int4range(43216, 43226, '[)'),
    int4range(43232, 43256, '[)'),
    int4range(43259, 43260, '[)'),
    int4range(43261, 43310, '[)'),
    int4range(43312, 43348, '[)'),
    int4range(43360, 43389, '[)'),
    int4range(43392, 43457, '[)'),
    int4range(43471, 43482, '[)'),
    int4range(43488, 43519, '[)'),
    int4range(43520, 43575, '[)'),
    int4range(43584, 43598, '[)'),
    int4range(43600, 43610, '[)'),
    int4range(43616, 43639, '[)'),
    int4range(43642, 43715, '[)'),
    int4range(43739, 43742, '[)'),
    int4range(43744, 43760, '[)'),
    int4range(43762, 43767, '[)'),
    int4range(43777, 43783, '[)'),
    int4range(43785, 43791, '[)'),
    int4range(43793, 43799, '[)'),
    int4range(43808, 43815, '[)'),
    int4range(43816, 43823, '[)'),
    int4range(43824, 43867, '[)'),
    int4range(43868, 43882, '[)'),
    int4range(43888, 44011, '[)'),
    int4range(44012, 44014, '[)'),
    int4range(44016, 44026, '[)'),
    int4range(44032, 55204, '[)'),
    int4range(55216, 55239, '[)'),
    int4range(55243, 55292, '[)'),
    int4range(63744, 64110, '[)'),
    int4range(64112, 64218, '[)'),
    int4range(64256, 64263, '[)'),
    int4range(64275, 64280, '[)'),
    int4range(64285, 64297, '[)'),
    int4range(64298, 64311, '[)'),
    int4range(64312, 64317, '[)'),
    int4range(64318, 64319, '[)'),
    int4range(64320, 64322, '[)'),
    int4range(64323, 64325, '[)'),
    int4range(64326, 64434, '[)'),
    int4range(64467, 64830, '[)'),
    int4range(64848, 64912, '[)'),
    int4range(64914, 64968, '[)'),
    int4range(65008, 65020, '[)'),
    int4range(65024, 65040, '[)'),
    int4range(65056, 65072, '[)'),
    int4range(65136, 65141, '[)'),
    int4range(65142, 65277, '[)'),
    int4range(65296, 65306, '[)'),
    int4range(65313, 65339, '[)'),
    int4range(65345, 65371, '[)'),
    int4range(65382, 65471, '[)'),
    int4range(65474, 65480, '[)'),
    int4range(65482, 65488, '[)'),
    int4range(65490, 65496, '[)'),
    int4range(65498, 65501, '[)'),
    int4range(65536, 65548, '[)'),
    int4range(65549, 65575, '[)'),
    int4range(65576, 65595, '[)'),
    int4range(65596, 65598, '[)'),
    int4range(65599, 65614, '[)'),
    int4range(65616, 65630, '[)'),
    int4range(65664, 65787, '[)'),
    int4range(65799, 65844, '[)'),
    int4range(65856, 65913, '[)'),
    int4range(65930, 65932, '[)'),
    int4range(66045, 66046, '[)'),
    int4range(66176, 66205, '[)'),
    int4range(66208, 66257, '[)'),
    int4range(66272, 66300, '[)'),
    int4range(66304, 66340, '[)'),
    int4range(66349, 66379, '[)'),
    int4range(66384, 66427, '[)'),
    int4range(66432, 66462, '[)'),
    int4range(66464, 66500, '[)'),
    int4range(66504, 66512, '[)'),
    int4range(66513, 66518, '[)'),
    int4range(66560, 66718, '[)'),
    int4range(66720, 66730, '[)'),
    int4range(66736, 66772, '[)'),
    int4range(66776, 66812, '[)'),
    int4range(66816, 66856, '[)'),
    int4range(66864, 66916, '[)'),
    int4range(66928, 66939, '[)'),
    int4range(66940, 66955, '[)'),
    int4range(66956, 66963, '[)'),
    int4range(66964, 66966, '[)'),
    int4range(66967, 66978, '[)'),
    int4range(66979, 66994, '[)'),
    int4range(66995, 67002, '[)'),
    int4range(67003, 67005, '[)'),
    int4range(67072, 67383, '[)'),
    int4range(67392, 67414, '[)'),
    int4range(67424, 67432, '[)'),
    int4range(67456, 67462, '[)'),
    int4range(67463, 67505, '[)'),
    int4range(67506, 67515, '[)'),
    int4range(67584, 67590, '[)'),
    int4range(67592, 67593, '[)'),
    int4range(67594, 67638, '[)'),
    int4range(67639, 67641, '[)'),
    int4range(67644, 67645, '[)'),
    int4range(67647, 67670, '[)'),
    int4range(67672, 67703, '[)'),
    int4range(67705, 67743, '[)'),
    int4range(67751, 67760, '[)'),
    int4range(67808, 67827, '[)'),
    int4range(67828, 67830, '[)'),
    int4range(67835, 67868, '[)'),
    int4range(67872, 67898, '[)'),
    int4range(67968, 68024, '[)'),
    int4range(68028, 68048, '[)'),
    int4range(68050, 68100, '[)'),
    int4range(68101, 68103, '[)'),
    int4range(68108, 68116, '[)'),
    int4range(68117, 68120, '[)'),
    int4range(68121, 68150, '[)'),
    int4range(68152, 68155, '[)'),
    int4range(68159, 68169, '[)'),
    int4range(68192, 68223, '[)'),
    int4range(68224, 68256, '[)'),
    int4range(68288, 68296, '[)'),
    int4range(68297, 68327, '[)'),
    int4range(68331, 68336, '[)'),
    int4range(68352, 68406, '[)'),
    int4range(68416, 68438, '[)'),
    int4range(68440, 68467, '[)'),
    int4range(68472, 68498, '[)'),
    int4range(68521, 68528, '[)'),
    int4range(68608, 68681, '[)'),
    int4range(68736, 68787, '[)'),
    int4range(68800, 68851, '[)'),
    int4range(68858, 68904, '[)'),
    int4range(68912, 68922, '[)'),
    int4range(69216, 69247, '[)'),
    int4range(69248, 69290, '[)'),
    int4range(69291, 69293, '[)'),
    int4range(69296, 69298, '[)'),
    int4range(69376, 69416, '[)'),
    int4range(69424, 69461, '[)'),
    int4range(69488, 69510, '[)'),
    int4range(69552, 69580, '[)'),
    int4range(69600, 69623, '[)'),
    int4range(69632, 69703, '[)'),
    int4range(69714, 69750, '[)'),
    int4range(69759, 69819, '[)'),
    int4range(69826, 69827, '[)'),
    int4range(69840, 69865, '[)'),
    int4range(69872, 69882, '[)'),
    int4range(69888, 69941, '[)'),
    int4range(69942, 69952, '[)'),
    int4range(69956, 69960, '[)'),
    int4range(69968, 70004, '[)'),
    int4range(70006, 70007, '[)'),
    int4range(70016, 70085, '[)'),
    int4range(70089, 70093, '[)'),
    int4range(70094, 70107, '[)'),
    int4range(70108, 70109, '[)'),
    int4range(70113, 70133, '[)'),
    int4range(70144, 70162, '[)'),
    int4range(70163, 70200, '[)'),
    int4range(70206, 70207, '[)'),
    int4range(70272, 70279, '[)'),
    int4range(70280, 70281, '[)'),
    int4range(70282, 70286, '[)'),
    int4range(70287, 70302, '[)'),
    int4range(70303, 70313, '[)'),
    int4range(70320, 70379, '[)'),
    int4range(70384, 70394, '[)'),
    int4range(70400, 70404, '[)'),
    int4range(70405, 70413, '[)'),
    int4range(70415, 70417, '[)'),
    int4range(70419, 70441, '[)'),
    int4range(70442, 70449, '[)'),
    int4range(70450, 70452, '[)'),
    int4range(70453, 70458, '[)'),
    int4range(70459, 70469, '[)'),
    int4range(70471, 70473, '[)'),
    int4range(70475, 70478, '[)'),
    int4range(70480, 70481, '[)'),
    int4range(70487, 70488, '[)'),
    int4range(70493, 70500, '[)'),
    int4range(70502, 70509, '[)'),
    int4range(70512, 70517, '[)'),
    int4range(70656, 70731, '[)'),
    int4range(70736, 70746, '[)'),
    int4range(70750, 70754, '[)'),
    int4range(70784, 70854, '[)'),
    int4range(70855, 70856, '[)'),
    int4range(70864, 70874, '[)'),
    int4range(71040, 71094, '[)'),
    int4range(71096, 71105, '[)'),
    int4range(71128, 71134, '[)'),
    int4range(71168, 71233, '[)'),
    int4range(71236, 71237, '[)'),
    int4range(71248, 71258, '[)'),
    int4range(71296, 71353, '[)'),
    int4range(71360, 71370, '[)'),
    int4range(71424, 71451, '[)'),
    int4range(71453, 71468, '[)'),
    int4range(71472, 71484, '[)'),
    int4range(71488, 71495, '[)'),
    int4range(71680, 71739, '[)'),
    int4range(71840, 71923, '[)'),
    int4range(71935, 71943, '[)'),
    int4range(71945, 71946, '[)'),
    int4range(71948, 71956, '[)'),
    int4range(71957, 71959, '[)'),
    int4range(71960, 71990, '[)'),
    int4range(71991, 71993, '[)'),
    int4range(71995, 72004, '[)'),
    int4range(72016, 72026, '[)'),
    int4range(72096, 72104, '[)'),
    int4range(72106, 72152, '[)'),
    int4range(72154, 72162, '[)'),
    int4range(72163, 72165, '[)'),
    int4range(72192, 72255, '[)'),
    int4range(72263, 72264, '[)'),
    int4range(72272, 72346, '[)'),
    int4range(72349, 72350, '[)'),
    int4range(72368, 72441, '[)'),
    int4range(72704, 72713, '[)'),
    int4range(72714, 72759, '[)'),
    int4range(72760, 72769, '[)'),
    int4range(72784, 72813, '[)'),
    int4range(72818, 72848, '[)'),
    int4range(72850, 72872, '[)'),
    int4range(72873, 72887, '[)'),
    int4range(72960, 72967, '[)'),
    int4range(72968, 72970, '[)'),
    int4range(72971, 73015, '[)'),
    int4range(73018, 73019, '[)'),
    int4range(73020, 73022, '[)'),
    int4range(73023, 73032, '[)'),
    int4range(73040, 73050, '[)'),
    int4range(73056, 73062, '[)'),
    int4range(73063, 73065, '[)'),
    int4range(73066, 73103, '[)'),
    int4range(73104, 73106, '[)'),
    int4range(73107, 73113, '[)'),
    int4range(73120, 73130, '[)'),
    int4range(73440, 73463, '[)'),
    int4range(73648, 73649, '[)'),
    int4range(73664, 73685, '[)'),
    int4range(73728, 74650, '[)'),
    int4range(74752, 74863, '[)'),
    int4range(74880, 75076, '[)'),
    int4range(77712, 77809, '[)'),
    int4range(77824, 78895, '[)'),
    int4range(82944, 83527, '[)'),
    int4range(92160, 92729, '[)'),
    int4range(92736, 92767, '[)'),
    int4range(92768, 92778, '[)'),
    int4range(92784, 92863, '[)'),
    int4range(92864, 92874, '[)'),
    int4range(92880, 92910, '[)'),
    int4range(92912, 92917, '[)'),
    int4range(92928, 92983, '[)'),
    int4range(92992, 92996, '[)'),
    int4range(93008, 93018, '[)'),
    int4range(93019, 93026, '[)'),
    int4range(93027, 93048, '[)'),
    int4range(93053, 93072, '[)'),
    int4range(93760, 93847, '[)'),
    int4range(93952, 94027, '[)'),
    int4range(94031, 94088, '[)'),
    int4range(94095, 94112, '[)'),
    int4range(94176, 94178, '[)'),
    int4range(94179, 94181, '[)'),
    int4range(94192, 94194, '[)'),
    int4range(94208, 100344, '[)'),
    int4range(100352, 101590, '[)'),
    int4range(101632, 101641, '[)'),
    int4range(110576, 110580, '[)'),
    int4range(110581, 110588, '[)'),
    int4range(110589, 110591, '[)'),
    int4range(110592, 110883, '[)'),
    int4range(110928, 110931, '[)'),
    int4range(110948, 110952, '[)'),
    int4range(110960, 111356, '[)'),
    int4range(113664, 113771, '[)'),
    int4range(113776, 113789, '[)'),
    int4range(113792, 113801, '[)'),
    int4range(113808, 113818, '[)'),
    int4range(113821, 113823, '[)'),
    int4range(118528, 118574, '[)'),
    int4range(118576, 118599, '[)'),
    int4range(119141, 119146, '[)'),
    int4range(119149, 119155, '[)'),
    int4range(119163, 119171, '[)'),
    int4range(119173, 119180, '[)'),
    int4range(119210, 119214, '[)'),
    int4range(119362, 119365, '[)'),
    int4range(119520, 119540, '[)'),
    int4range(119648, 119673, '[)'),
    int4range(119808, 119893, '[)'),
    int4range(119894, 119965, '[)'),
    int4range(119966, 119968, '[)'),
    int4range(119970, 119971, '[)'),
    int4range(119973, 119975, '[)'),
    int4range(119977, 119981, '[)'),
    int4range(119982, 119994, '[)'),
    int4range(119995, 119996, '[)'),
    int4range(119997, 120004, '[)'),
    int4range(120005, 120070, '[)'),
    int4range(120071, 120075, '[)'),
    int4range(120077, 120085, '[)'),
    int4range(120086, 120093, '[)'),
    int4range(120094, 120122, '[)'),
    int4range(120123, 120127, '[)'),
    int4range(120128, 120133, '[)'),
    int4range(120134, 120135, '[)'),
    int4range(120138, 120145, '[)'),
    int4range(120146, 120486, '[)'),
    int4range(120488, 120513, '[)'),
    int4range(120514, 120539, '[)'),
    int4range(120540, 120571, '[)'),
    int4range(120572, 120597, '[)'),
    int4range(120598, 120629, '[)'),
    int4range(120630, 120655, '[)'),
    int4range(120656, 120687, '[)'),
    int4range(120688, 120713, '[)'),
    int4range(120714, 120745, '[)'),
    int4range(120746, 120771, '[)'),
    int4range(120772, 120780, '[)'),
    int4range(120782, 120832, '[)'),
    int4range(121344, 121399, '[)'),
    int4range(121403, 121453, '[)'),
    int4range(121461, 121462, '[)'),
    int4range(121476, 121477, '[)'),
    int4range(121499, 121504, '[)'),
    int4range(121505, 121520, '[)'),
    int4range(122624, 122655, '[)'),
    int4range(122880, 122887, '[)'),
    int4range(122888, 122905, '[)'),
    int4range(122907, 122914, '[)'),
    int4range(122915, 122917, '[)'),
    int4range(122918, 122923, '[)'),
    int4range(123136, 123181, '[)'),
    int4range(123184, 123198, '[)'),
    int4range(123200, 123210, '[)'),
    int4range(123214, 123215, '[)'),
    int4range(123536, 123567, '[)'),
    int4range(123584, 123642, '[)'),
    int4range(124896, 124903, '[)'),
    int4range(124904, 124908, '[)'),
    int4range(124909, 124911, '[)'),
    int4range(124912, 124927, '[)'),
    int4range(124928, 125125, '[)'),
    int4range(125127, 125143, '[)'),
    int4range(125184, 125260, '[)'),
    int4range(125264, 125274, '[)'),
    int4range(126065, 126124, '[)'),
    int4range(126125, 126128, '[)'),
    int4range(126129, 126133, '[)'),
    int4range(126209, 126254, '[)'),
    int4range(126255, 126270, '[)'),
    int4range(126464, 126468, '[)'),
    int4range(126469, 126496, '[)'),
    int4range(126497, 126499, '[)'),
    int4range(126500, 126501, '[)'),
    int4range(126503, 126504, '[)'),
    int4range(126505, 126515, '[)'),
    int4range(126516, 126520, '[)'),
    int4range(126521, 126522, '[)'),
    int4range(126523, 126524, '[)'),
    int4range(126530, 126531, '[)'),
    int4range(126535, 126536, '[)'),
    int4range(126537, 126538, '[)'),
    int4range(126539, 126540, '[)'),
    int4range(126541, 126544, '[)'),
    int4range(126545, 126547, '[)'),
    int4range(126548, 126549, '[)'),
    int4range(126551, 126552, '[)'),
    int4range(126553, 126554, '[)'),
    int4range(126555, 126556, '[)'),
    int4range(126557, 126558, '[)'),
    int4range(126559, 126560, '[)'),
    int4range(126561, 126563, '[)'),
    int4range(126564, 126565, '[)'),
    int4range(126567, 126571, '[)'),
    int4range(126572, 126579, '[)'),
    int4range(126580, 126584, '[)'),
    int4range(126585, 126589, '[)'),
    int4range(126590, 126591, '[)'),
    int4range(126592, 126602, '[)'),
    int4range(126603, 126620, '[)'),
    int4range(126625, 126628, '[)'),
    int4range(126629, 126634, '[)'),
    int4range(126635, 126652, '[)'),
    int4range(127232, 127245, '[)'),
    int4range(130032, 130042, '[)'),
    int4range(131072, 173792, '[)'),
    int4range(173824, 177977, '[)'),
    int4range(177984, 178206, '[)'),
    int4range(178208, 183970, '[)'),
    int4range(183984, 191457, '[)'),
    int4range(194560, 195102, '[)'),
    int4range(196608, 201547, '[)'),
    int4range(917760, 918000, '[)')
  ];
BEGIN IF input_text = '' THEN RETURN false;
END IF;
FOR char_index IN 1..char_length(input_text) LOOP codepoint := ascii(substr(input_text, char_index, 1));
IF codepoint = 32 THEN CONTINUE;
END IF;
IF NOT (codepoint <@ ANY (allowed_ranges)) THEN RETURN false;
END IF;
END LOOP;
RETURN true;
END;
$function$;
CREATE OR REPLACE FUNCTION public.has_valid_entry_title(input_text text) RETURNS boolean LANGUAGE sql IMMUTABLE PARALLEL SAFE STRICT AS $function$
SELECT public.has_only_letters_numbers_spaces(
        regexp_replace(input_text, '[&,():]', '', 'g')
    );
$function$;
CREATE OR REPLACE FUNCTION public.is_reviewer() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER
SET search_path TO '' AS $function$
select exists (
        select 1
        from public.reviewers
        where user_id = (
                select auth.uid()
            )
    );
$function$;
CREATE OR REPLACE FUNCTION public.create_profile_for_new_user() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path TO '' AS $function$ begin
insert into public.profiles (id, first_name, last_name)
values (
        new.id,
        nullif(
            btrim(new.raw_user_meta_data->>'first_name'),
            ''
        ),
        nullif(
            btrim(new.raw_user_meta_data->>'last_name'),
            ''
        )
    ) on conflict (id) do nothing;
return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.review_entry(
        entry_id uuid,
        decision text,
        note text DEFAULT NULL::text
    ) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER
SET search_path TO 'public' AS $function$
declare clean_note text := nullif(btrim(note), '');
changed int;
begin if coalesce(public.is_reviewer(), false) is not true then return false;
end if;
if decision not in ('published', 'returned') then return false;
end if;
if clean_note is not null
and char_length(clean_note) > 500 then return false;
end if;
update public.entries
set status = decision,
    review_note = case
        when decision = 'returned' then clean_note
        else null
    end
where id = entry_id
    and status = 'pending';
get diagnostics changed = row_count;
return changed = 1;
end;
$function$;
create table public.entries (
    id uuid default gen_random_uuid() not null,
    title text not null,
    title_kh text,
    description text not null,
    description_kh text,
    category text not null,
    contributor text not null,
    contributor_kh text,
    place text,
    place_kh text,
    photo_url text,
    created_at timestamp with time zone default now() not null,
    owner uuid not null,
    phases jsonb,
    characters jsonb,
    garments jsonb,
    display_order integer,
    photo_is_ai boolean default false not null,
    sources text,
    sources_kh text,
    status text default 'pending'::text not null,
    review_note text,
    constraint entries_pkey PRIMARY KEY (id)
);
create table public.reviewers (
    user_id uuid not null,
    constraint reviewers_pkey PRIMARY KEY (user_id)
);
create table public.profiles (
    id uuid not null,
    created_at timestamp with time zone default now() not null,
    first_name text,
    last_name text,
    constraint profiles_pkey PRIMARY KEY (id)
);
insert into public.entries (
        id,
        title,
        title_kh,
        description,
        description_kh,
        category,
        contributor,
        contributor_kh,
        place,
        place_kh,
        photo_url,
        created_at,
        owner,
        phases,
        characters,
        garments,
        display_order,
        photo_is_ai,
        sources,
        sources_kh,
        status,
        review_note
    ) overriding system value
select id,
    title,
    title_kh,
    description,
    description_kh,
    category,
    contributor,
    contributor_kh,
    place,
    place_kh,
    photo_url,
    created_at,
    owner,
    phases,
    characters,
    garments,
    display_order,
    photo_is_ai,
    sources,
    sources_kh,
    status,
    review_note
from json_populate_recordset(
        null::public.entries,
        E'[{"id":"a06e5a7d-52b2-4f2e-aab0-40f63368edd2","title":"Music, Instrumentation & Narrative Soundscapes","title_kh":"តន្ត្រី និងឧបករណ៍សម្រាប់បង្ហាញរឿង","description":"A complete catalog of Yike musical accompaniment, showing how rhythmic patterns drive dramatic narrative. Centers on the Skor Yike (graduated frame drums), alongside the Tromuo (spiked fiddle), Krap (bamboo clappers), and Chhing (finger cymbals) — with tempo signaling tension, royal arrivals, comedy, or battle.","description_kh":"កម្រងឯកសារពេញលេញនៃការប្រគុំតន្ត្រីយីកេ ដែលបង្ហាញពីរបៀបដែលចង្វាក់ភ្លេងជំរុញសាច់រឿង។ ផ្តោតសំខាន់លើស្គរយីកេ រួមជាមួយនឹងទ្រអ៊ូ កាប់ (Krap) និងឈិង — ដោយប្រើចង្វាក់ដើម្បីបញ្ជាក់ពីភាពតានតឹង ការយាងមករបស់ស្តេច ឈុតកំប្លែង ឬការប្រយុទ្ធ។","category":"Music","contributor":"Furina","contributor_kh":"អ្នកចម្រៀងយីកេដ៏ល្បី និងការថតវាលសម្លេង","place":"Cambodia","place_kh":"កម្ពុជា","photo_url":"/entries/khmer-traditional-music-instruments.jpg","created_at":"2026-09-26T16:26:34.890994+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":null,"garments":null,"display_order":3,"photo_is_ai":false,"sources":"Master Yike percussionists; acoustic field recordings and musical transcriptions","sources_kh":"","status":"published","review_note":null}, 
 {"id":"b376624c-6392-456e-82c6-6ba14dc74b4d","title":"Performance Structure, Staging & Movement","title_kh":"រចនាសម្ព័ន្ធការសម្តែង ការរៀបចំ និងចលនា","description":"Documentation of traditional Yike performance structures and choreographic movement. This entry covers the ritualistic opening ceremony (Hom Rong), the invocation of ancestral teachers, stage geography, vocal call-and-response dynamics, and ensemble cast organization (typically ranging from 12 to 25 performers including actors, musicians, and chorus).","description_kh":"ឯកសារចងក្រងអំពីរចនាសម្ព័ន្ធការសម្តែងល្ខោនយីកេបុរាណ និងចលនាក្បាច់រាំ។ ផ្នែកនេះគ្របដណ្តប់លើពិធីបើកឆាក (ហោមរោង) ការរំលឹកគុណគ្រូបាធ្យាយ ទីតាំងឆាក សំនៀងឆ្លើយឆ្លង និងការរៀបចំក្រុមសម្តែង (ជាទូទៅមានពី ១២ ទៅ ២៥ នាក់ រួមមានតួសម្តែង អ្នកភ្លេង និងអ្នកច្រៀងបន្ទរ)។","category":"Performance","contributor":"Keo Phlyna","contributor_kh":"យីកេ - វិគីភីឌា","place":"Cambodia","place_kh":"កម្ពុជា","photo_url":"/entries/entry2.png","created_at":"2026-09-26T16:25:34.890994+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":[{"kh": "ហោមរោង (Hom Rong)", "num": "01", "text": "Serves as a sacred ceremonial prelude performed by dancers to pay tribute to ancestral artistic masters (Kru), purify the performance ground, and invoke divine spiritual protection for the troupe.", "phase": "Ceremonial Blessing", "photo": "/entries/yike-hom-rong.jpg", "title": "Ceremonial Blessing", "textKh": "បម្រើជាពិធីបើកឆាកដ៏ស័ក្តិសិទ្ធិដែលសម្តែងដោយអ្នករបាំ ដើម្បីគោរពវិញ្ញាណក្ខន្ធគ្រូសិល្បៈ (គ្រូ) បន្សុទ្ធទីតាំងសម្តែង និងសុំសេចក្តីសុខពីបារមីឱ្យជួយការពារក្រុមសម្តែង។"}, {"kh": "ក្បួនស្គរមេ (Skor Mei Call)", "num": "02", "text": "Captures the community' 's attention through the commanding strokes of the master Skor Mei frame drum, establishing ensemble tempo while signaling upcoming character entrances and scene changes.", "phase": "Percussive Overture", "photo": "/entries/skor-mei-call.jpg", "title": "Percussive Overture", "textKh": "ទាក់ទាញចំណាប់អារម្មណ៍សហគមន៍តាមរយៈការទូងស្គរមេយ៉ាងមានអំណាច ដើម្បីកំណត់ចង្វាក់ភ្លេង ព្រមទាំងផ្តល់សញ្ញាប្រាប់ពីការចេញមករបស់តួអង្គ និងការផ្លាស់ប្តូរឈុតឆាក។"}, {"kh": "ការសម្តែង និង ចលនា (Rom Kbach)", "num": "03", "text": "Enacts the main story within an open in-the-round setting, blending fluid Rom Kbach folk dance gestures with melismatic vocal monologues, dynamic song modes, and lively improvisational dialogue.", "phase": "Arena Drama & Movement", "photo": "/entries/arena-drama.jpg", "title": "Arena Drama & Movement", "textKh": "សម្តែងសាច់រឿងគោលនៅទីធ្លាកណ្តាល ដោយផ្សំបញ្ចូលគ្នានូវកាយវិការរបាំប្រពៃណី ការច្រៀងរៀបរាប់ ការផ្លាស់ប្តូរបទចម្រៀង និងការសន្ទនាភ្លាមៗ (improvisation) យ៉ាងរស់រវើក។"}, {"kh": "ការបញ្ចប់ (Recessional)", "num": "04", "text": "Brings the dramatic story to an orderly close as melodic string instruments and secondary drums gradually fade out, leaving the lead Skor Mei drum to sound final solo percussive rhythms.", "phase": "Percussive Resolution", "photo": "/entries/ending.jpg", "title": "Percussive Resolution", "textKh": "បញ្ចប់សាច់រឿងដោយសណ្តាប់ធ្នាប់ ខណៈឧបករណ៍ភ្លេងខ្សែ និងស្គររងបន្ធូរសំឡេងបន្តិចម្តងៗ ទុកឱ្យស្គរមេវាយចង្វាក់បញ្ចប់តែឯង។"}],"characters":null,"garments":null,"display_order":2,"photo_is_ai":false,"sources":"Yike - Wikipedia","sources_kh":"","status":"published","review_note":null}, 
 {"id":"027696dc-7bea-479f-89dd-d7cb5e84f60a","title":"Living Traditions: Oral History of Yike Performers","title_kh":"ប្រវត្តិសាស្ត្រដ៏រស់នៅ: ការពិភាក្សាប្រវត្តិនៃអ្នកសម្តែង Yike","description":"Human-centered oral histories of veteran and contemporary Yike artists — knowledge transmission, passion for preserving Khmer heritage, post-war struggle, and reflections on performance art''s future in the digital age.","description_kh":"ប្រវត្តិប្រាប់តៗគ្នាដែលផ្តោតលើមនុស្ស ពីសិល្បករយីកេជើងចាស់ និងសហសម័យ — ការផ្ទេរចំណេះដឹង ចំណង់ចំណូលចិត្តក្នុងការអភិរក្សកេរដំណែលខ្មែរ ការតស៊ូក្រោយសង្គ្រាម និងការឆ្លុះបញ្ចាំងពីអនាគតសិល្បៈទស្សនីយភាពក្នុងយុគសម័យឌីជីថល។","category":"Oral History","contributor":"Furina","contributor_kh":"","place":"Cambodia","place_kh":"កម្ពុជា","photo_url":"/entries/oral-history.jpg","created_at":"2026-09-26T16:28:34.890994+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":null,"garments":null,"display_order":5,"photo_is_ai":false,"sources":"Master Sobpa Sith and other living Yike practitioners across generations, Khmer Times","sources_kh":"លោក សុបប៉ា សិត និងអ្នកសម្តែងយីកេដ៏រស់រវើកក្នុងជំនាន់ផ្សេងៗ, Khmer Times","status":"published","review_note":null}, 
 {"id":"ef3a3c47-5e30-4a32-837f-8ae4a423931d","title":"Lakhon Bassac","title_kh":"ល្ខោនបាសាក់","description":"Lakhon Bassac (ល្ខោនបាសាក់) is a vibrant form of traditional Cambodian folk theater and operatic drama that originated in the early 20th century among Khmer communities along the Bassac River in Kampuchea Krom before expanding nationwide in the 1930s as accessible entertainment for the general public. Uniquely fusing traditional Khmer storytelling, Buddhist moral philosophy, and folk legends with Sino-Vietnamese operatic influences, it incorporates exaggerated facial painting, elaborate costuming, stylized vocal recitative, acrobatic swordplay, and unscripted comedic banter. Driven by a live traditional ensemble featuring the signature skor bassac drum, tro bowed fiddles, and the khim hammered dulcimer, performances bring to life moral conflicts between virtue and evil drawn from Jataka tales and the Reamker through iconic character archetypes like noble princes, demonic giants (Yeak), wise hermits (Ta Eiysey), and humorous clowns.","description_kh":"ល្ខោនបាសាក់ គឺជាទម្រង់សិល្បៈទស្សនីយភាពប្រជាប្រិយ និងជាល្ខោននិយាយ-ច្រៀងបែបប្រពៃណីខ្មែរ ដែលបានបដិសន្ធិឡើងនៅដើមសតវត្សរ៍ទី២០ តាមបណ្តោយដងទន្លេបាសាក់ក្នុងដែនដីកម្ពុជាក្រោម មុនពេលរីករាលដាលយ៉ាងទូលំទូលាយនៅទូទាំងប្រទេសកម្ពុជានៅទសវត្សរ៍ឆ្នាំ១៩៣០ ក្នុងនាមជាទម្រង់សិល្បៈកម្សាន្តសម្រាប់មហាជនទូទៅ។ ទម្រង់ល្ខោននេះបានបញ្ជ្រៀបបញ្ចូលគ្នាយ៉ាងផ្អែមល្ហែមរវាងការរៀបរាប់សាច់រឿងប្រពៃណីខ្មែរ ទស្សនវិជ្ជាព្រះពុទ្ធសាសនា និងរឿងព្រេងនិទាន ជាមួយនឹងឥទ្ធិពលល្ខោនអូប៉េរ៉ាចិន និងវៀតណាម ដោយរួមបញ្ចូលការលាបម្សៅមុខយ៉ាងលេចធ្លោ ការស្លៀកពាក់ចម្រុះពណ៌ ការច្រៀងតាមរចនាបថពិសេស ការសម្តែងក្បាច់គុនប្រយុទ្ធ និងការបង្កើតឈុតឆាកកំប្លែងភ្លាមៗនៅលើឆាក។ អមដោយវង់តន្ត្រីផ្ទាល់ដែលមានឧបករណ៍សំខាន់ៗដូចជា ស្គរបាសាក់ ទ្រ និងឃឹម ការសម្តែងបានលាតត្រដាងពីជម្លោះសីលធម៌រវាងអំពើល្អ និងអំពើអាក្រក់ ដែលដកស្រង់ចេញពីរឿងជាតក និងរឿងរាមកេរ្តិ៍ តាមរយៈតួអង្គប្រពៃណីសំខាន់ៗដូចជា ព្រះរាជបុត្រ យក្ស លោកតាឥសី និងតួកំប្លែង។","category":"History","contributor":"Furina","contributor_kh":"","place":"Cambodia","place_kh":"កម្ពុជា","photo_url":"https://qmwjgundjugwouoybobp.supabase.co/storage/v1/object/public/photos/fd0025a7-f224-4af1-80dd-5601f664569c/929cf9fa-d06a-4cda-9477-74a0aa4d5e0c.jpg","created_at":"2026-10-16T08:06:09.294711+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":null,"garments":null,"display_order":null,"photo_is_ai":false,"sources":"Ministry of Culture and Fine Arts, Cambodia","sources_kh":"ក្រសួងវប្បធម៌ និងវិចិត្រសិល្បៈ","status":"published","review_note":null}, 
 {"id":"f52b7e63-63f3-402f-a511-eb5ecdadd8f3","title":"Costume Symbolism and Character Archetypes","title_kh":"និមិត្តសញ្ញាសំលៀកបំពាក់ និងគំរូតួអង្គ","description":"In Lakhon Yike, costumes and character designs bridge the gap between sacred court traditions and rural folk accessibility. Unlike classical court dance dramas that enforce rigid, ornate costuming, Yike balances traditional visual symbolism with practical, expressive mobility suited for village audiences.","description_kh":"នៅក្នុងល្ខោនយីកេ សំលៀកបំពាក់ និងការរចនាតួអង្គបានផ្សារភ្ជាប់គម្លាតរវាងប្រពៃណីរាជវាំងដ៏ស័ក្តិសិទ្ធិ និងភាពសាមញ្ញរបស់ប្រជាជន។ មិនដូចរបាំព្រះរាជទ្រព្យដែលតម្រូវឱ្យស្លៀកពាក់ប្រណីតស្មុគស្មាញ យីកេធ្វើឱ្យមានតុល្យភាពរវាងនិមិត្តសញ្ញាប្រពៃណី និងភាពងាយស្រួលក្នុងការធ្វើចលនា ដែលស័ក្តិសមសម្រាប់ទស្សនិកជននៅតាមភូមិស្រុក។","category":"Costume","contributor":"Furina","contributor_kh":"អ្នករចនាសំលៀកបំពាក់និងអ្នកធ្វើសម្លៀកបំពាក់ជំនាញ","place":"Cambodia","place_kh":"កម្ពុជា","photo_url":"/entries/costume.png","created_at":"2026-09-26T16:27:34.890994+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":[{"kh": "នាយរោង (Neay Rong)", "tag": "Royal Crown & Kben", "role": "The Prince / Hero", "text": "Represents noble leadership, moral righteousness (Dharma), and courage. Dressed in an embroidered tunic paired with the Sampot Chang Kben and a golden Mokot crown.", "photo": "/entries/prince.jpg", "textKh": "តំណាងឱ្យភាពជាអ្នកដឹកនាំដ៏ខ្ពង់ខ្ពស់ ធម៌ និងភាពក្លាហាន។ ស្លៀកពាក់អាវប៉ាក់ ជាមួយសំពត់ចងក្បិន និងពាក់មកុដមាស។"}, {"kh": "នាង (Neang)", "tag": "Silk Hol & Sbai", "role": "The Princess", "text": "Embodies classical grace, modesty, and emotional depth. Adorned in an ikat-patterned Sampot Hol silk skirt and a flowing, pleated Sbai shoulder shawl.", "photo": "/entries/princess.jpg", "textKh": "បម្រើជានិមិត្តសញ្ញានៃមហិច្ឆតា និងការល្បងប្រាជ្ញា។ សម្គាល់ដោយអាវធំពណ៌ងងឹត ការគូសមុខ ឬពាក់មុខយក្សពាក់កណ្តាល និងកាន់ដំបងឈើជាអាវុធ។"}, {"kh": "យក្ស (Yeak)", "tag": "Mask & Dark Attire", "role": "The Ogre / Giant", "text": "Serves as a dynamic symbol of raw ambition and spiritual trials. Identified by dark jackets, dramatic face paint or half-masks, and a wooden club prop.", "photo": "/entries/yeak.jpg", "textKh": "បម្រើជានិមិត្តសញ្ញានៃមហិច្ឆតា និងការល្បងប្រាជ្ញា។ សម្គាល់ដោយអាវធំពណ៌ងងឹត ការគូសមុខ ឬពាក់មុខយក្សពាក់កណ្តាល និងកាន់ដំបងឈើជាអាវុធ។"}, {"kh": "ត្លុក (Tlak)", "tag": "Peasant Attire & Krama", "role": "The Clown / Narrator", "text": "Provides comedic relief and folk wisdom directly to rural audiences. Wears plain peasant attire paired with the iconic checkered Krama scarf.", "photo": "/entries/tlok.jpg", "textKh": "ផ្តល់ភាពកំប្លុកកំប្លែង និងគតិបណ្ឌិតប្រជាប្រិយដោយផ្ទាល់ទៅកាន់ទស្សនិកជន។ ស្លៀកពាក់សាមញ្ញបែបអ្នកស្រុក ជាមួយក្រមាបង់ក។"}],"garments":[{"kh": "សំពត់ចងក្បិន", "name": "Sampot Chang Kben", "text": "Tucked cloth wrap for male nobility symbolizing readiness, dignity, and martial strength.", "photo": "/entries/sampot-chong-kben.jpg", "textKh": "សំពត់ចងរុំសម្រាប់វណ្ណៈអភិជនបុរស ដែលតំណាងឱ្យការត្រៀមខ្លួន សេចក្តីថ្លៃថ្នូរ និងភាពខ្លាំងក្លា។"}, {"kh": "សំពត់ហូល", "name": "Sampot Hol", "text": "Handwoven ikat silk skirt whose complex patterns reflect female status and refinement.", "photo": "/entries/sampot-hol.jpg", "textKh": "សំពត់សូត្រត្បាញដោយដៃ ដែលមានក្បាច់រចនាស្មុគស្មាញឆ្លុះបញ្ចាំងពីឋានៈ និងភាពថ្លៃថ្នូររបស់ស្ត្រី។"}, {"kh": "ស្បៃ", "name": "Sbai", "text": "Pleated silk shoulder shawl draped diagonally, embodying modesty and grace.", "photo": "/entries/sbai.jpg", "textKh": "ស្បៃសូត្រមានផ្នត់សម្រាប់ឆៀងស្មា ដែលតំណាងឱ្យភាពសុភាពរាបសា និងភាពទន់ភ្លន់។"}, {"kh": "មកុដ", "name": "Mokot", "text": "Multi-tiered golden crown signifying royal authority and spiritual alignment.", "photo": "/entries/mkot.jpg", "textKh": "មកុដមាសមានច្រើនថ្នាក់ ដែលបង្ហាញពីអំណាចរាជវង្ស និងការផ្សារភ្ជាប់នឹងស្មារតីស័ក្តិសិទ្ធិ។"}],"display_order":4,"photo_is_ai":false,"sources":"Dept. of Performing Arts costume designers; senior wardrobe masters","sources_kh":"","status":"published","review_note":null}, 
 {"id":"ca591124-b331-48d5-8a68-93faa9601ab9","title":"History & Cultural Context of Lakhon Yike","title_kh":"ប្រវត្តិសាស្ត្រ និងបរិបទវប្បធម៌នៃល្ខោនយីកេ","description":"A foundational historical narrative detailing the origins, development, and cultural evolution of Lakhon Yike in Cambodia. It explores historical connections with Cham/Malay musical traditions, its flourishing in rural communities (particularly in Takeo province), royal patronage during the 20th century, and resilience in the post-1979 cultural reconstruction era.","description_kh":"អត្ថបទនិទានប្រវត្តិសាស្ត្រជាមូលដ្ឋានដែលរៀបរាប់ពីប្រភពដើម ការអភិវឌ្ឍ និងការវិវឌ្ឍផ្នែកវប្បធម៌នៃល្ខោនយីកេនៅកម្ពុជា។ វាស្វែងយល់ពីទំនាក់ទំនងប្រវត្តិសាស្ត្រជាមួយប្រពៃណីតន្ត្រីចាម/ម៉ាឡេ ភាពរុងរឿងរបស់វានៅតាមសហគមន៍ជនបទ (ជាពិសេសនៅខេត្តតាកែវ) ការឧបត្ថម្ភគាំទ្រពីព្រះបរមរាជវាំងកំឡុងសតវត្សទី២០ និងភាពធន់ក្នុងយុគសម័យស្តារវប្បធម៌ឡើងវិញក្រោយឆ្នាំ១៩៧៩។","category":"History","contributor":"Furina","contributor_kh":"","place":"Takeo","place_kh":"តាកែវ","photo_url":"/entries/entry1.jpg","created_at":"2026-09-26T16:24:34.890994+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":null,"garments":null,"display_order":1,"photo_is_ai":false,"sources":"Royal University of Fine Arts (RUFA)","sources_kh":"សាកលវិទ្យាល័យភូមិន្ទវិចិត្រសិល្បៈ (RUFA)","status":"published","review_note":null}, 
 {"id":"8fc3098d-e1c3-4b6d-b5bb-4b2cd66ac182","title":"Royal Ballet of Cambodia (Robam Preah Reach Trop)","title_kh":"របាំព្រះរាជទ្រព្យ","description":"The Royal Ballet of Cambodia, deeply intertwined with the Khmer royal court for over a millennium, is one of Southeast Asia''s most highly refined performing arts. Originally performed almost exclusively within the walls of the Royal Palace, it served a sacred purpose—acting as a bridge of communication between the gods, the kings, and the people of Cambodia. Renowned for its graceful, stylized gestures, the dance is characterized by arched backs, bent knees, and flexible hand postures (kbach) where every subtle finger movement conveys a specific narrative meaning, such as a flower blooming, a leaf falling, or a deep emotion. The performers, often representing celestial nymphs (Apsaras), gods, princes, giants, or monkeys, enact mythological tales and epic poems like the Reamker (the Khmer version of the Ramayana). Costumes are spectacular and heavy, featuring elaborate gold-thread embroidery, shimmering silk, and tall conical golden crowns (mokot). Accompanied by the rhythmic and melodic resonance of the traditional Pinpeat orchestra, the Royal Ballet was inscribed on UNESCO''s Representative List of the Intangible Cultural Heritage of Humanity in 2008 (originally proclaimed in 2003) and remains a profound symbol of Cambodian resilience and national identity.","description_kh":"របាំព្រះរាជទ្រព្យ គឺជាទម្រង់សិល្បៈរបាំបុរាណខ្មែរដែលមានទំនាក់ទំនងយ៉ាងជិតស្និទ្ធជាមួយព្រះបរមរាជវាំងអស់រយៈពេលជាងមួយពាន់ឆ្នាំមកហើយ។ ជាប្រពៃណី របាំនេះត្រូវបានសម្តែងស្ទើរតែផ្តាច់មុខនៅក្នុងព្រះបរមរាជវាំង ដើម្បីជាស្ពានផ្សារភ្ជាប់រវាងទេវតា ព្រះមហាក្សត្រ និងប្រជារាស្ត្រខ្មែរ។ របាំនេះមានភាពល្បីល្បាញដោយសារកាយវិការទន់ភ្លន់ ដែលតម្រូវឱ្យអ្នករបាំពត់ខ្លួន បត់ជង្គង់ និងមានភាពបត់បែនម្រាមដៃខ្ពស់ (ក្បាច់) ដោយចលនានីមួយៗមានអត្ថន័យច្បាស់លាស់ ដូចជាផ្ការីក ស្លឹកឈើជ្រុះ ឬការបង្ហាញពីមនោសញ្ចេតនា។ អ្នករបាំជារឿយៗដើរតួជាអប្សរា ទេវតា ព្រះរាម យក្ស ឬស្វា ដើម្បីសម្តែងនូវរឿងព្រេងនិទាន និងអក្សរសិល្ប៍រឿងរាមកេរ្តិ៍។ សម្លៀកបំពាក់អ្នករបាំមានភាពប្រណិតខ្លាំង ដោយមានការប៉ាក់ឌិនខ្សែមាស ក្រណាត់សូត្រដ៏ស្រស់ស្អាត និងការពាក់មកុដមាសយ៉ាងសង្ហា។ របាំនេះតែងតែសម្តែងអមដោយវង់ភ្លេងពិណពាទ្យ ហើយត្រូវបានអង្គការយូណេស្កូ (UNESCO) ចុះបញ្ជីជាបេតិកភណ្ឌវប្បធម៌អរូបីនៃមនុស្សជាតិនៅឆ្នាំ ២០០៣។ របាំព្រះរាជទ្រព្យគឺជានិមិត្តសញ្ញាដ៏ខ្ពង់ខ្ពស់នៃអត្តសញ្ញាណ វប្បធម៌ និងព្រលឹងជាតិខ្មែរ។","category":"Performance","contributor":"Furina","contributor_kh":"","place":"Phnom Penh","place_kh":"ភ្នំពេញ","photo_url":"https://qmwjgundjugwouoybobp.supabase.co/storage/v1/object/public/photos/10d83e38-4068-4c96-a48e-c3d94543e84c/7c541763-1127-47fd-9ef4-484bf5e2c18a.webp","created_at":"2026-10-18T06:21:25.321344+00:00","owner":"10d83e38-4068-4c96-a48e-c3d94543e84c","phases":null,"characters":null,"garments":null,"display_order":null,"photo_is_ai":false,"sources":"UNESCO Intangible Cultural Heritage Registry (Robam Preah Reach Trop), Ministry of Culture and Fine Arts, Cambodia, \\"Dance in Cambodia\\" by Toni Samantha Phim and Ashley Thompson","sources_kh":"ឯកសារចុះបញ្ជីបេតិកភណ្ឌវប្បធម៌អរូបីរបស់អង្គការយូណេស្កូ (UNESCO),ក្រសួងវប្បធម៌ និងវិចិត្រសិល្បៈ នៃព្រះរាជាណាចក្រកម្ពុជា","status":"published","review_note":null}, 
 {"id":"ce78cfc8-04f6-40e0-8a03-18bf3b21d992","title":"Lakhon Khol (Masked Theater)","title_kh":"ល្ខោនខោល","description":"Lakhon Khol is a traditional Cambodian masked dance theater that historically features an all-male cast, though modern adaptations occasionally include female performers. The art form is deeply rooted in local village communities and is dedicated exclusively to enacting episodes from the Reamker—the Khmer adaptation of the ancient Indian Ramayana epic. The performances focus heavily on the dramatic battles between the monkey army, led by Hanuman and Lord Rama, and the demon forces of the giant king Ravana. Performers do not speak; instead, the narrative is driven by a chorus of reciters and singers, accompanied by the rhythmic and energetic music of the traditional Pinpeat orchestra. A defining characteristic of Lakhon Khol is its spectacular, hand-crafted papier-mâché masks, which are vividly painted to denote different characters'' roles and personalities. Beyond entertainment, it holds deep spiritual significance, particularly at Wat Svay Andet in Kandal Province, where it is performed annually as a ritual to appease local guardian spirits, ensure a bountiful harvest, and ask for rain. Recognizing its cultural importance and vulnerability, Lakhon Khol Wat Svay Andet was inscribed on the UNESCO List of Intangible Cultural Heritage in Need of Urgent Safeguarding in 2018.","description_kh":"ល្ខោនខោល គឺជាទម្រង់សិល្បៈទស្សនីយភាពខ្មែរបុរាណមួយប្រភេទ ដែលជាប្រពៃណីតែងតែសម្តែងដោយបុរសសុទ្ធ (ទោះបីជានាពេលបច្ចុប្បន្នមានការចូលរួមពីស្ត្រីខ្លះក៏ដោយ)។ សាច់រឿងដែលត្រូវបានលើកយកមកសម្តែងនៅក្នុងល្ខោនខោលគឺដកស្រង់ចេញពីរឿងរាមកេរ្តិ៍ផ្តាច់មុខតែម្តង ជាពិសេសគឺផ្តោតទៅលើឈុតឆាកប្រយុទ្ធគ្នារវាងកងទ័ពស្វារបស់ព្រះរាម និងកងទ័ពយក្សរបស់ក្រុងរាវណៈ។ នៅក្នុងការសម្តែង អ្នករាំមិនមានការនិយាយស្តីនោះទេ គឺសាច់រឿងទាំងមូលត្រូវពឹងផ្អែកទៅលើអ្នកពោលនិងអ្នកច្រៀង ដោយមានការប្រគុំអមជាមួយនឹងវង់ភ្លេងពិណពាទ្យ។ លក្ខណៈពិសេសដាច់ដោយឡែករបស់ល្ខោនខោលគឺ អ្នកសម្តែងត្រូវពាក់មុខខ្មែរធ្វើពីក្រដាស ដែលមានការគូរគំនូរនិងលាបពណ៌យ៉ាងស្រស់ស្អាតដើម្បីតំណាងឱ្យតួអង្គនីមួយៗ។ ក្រៅពីការកម្សាន្ត ល្ខោនខោលមានទំនាក់ទំនងយ៉ាងជិតស្និទ្ធជាមួយជំនឿសាសនា និងសហគមន៍ ជាពិសេសនៅវត្តស្វាយអណ្តែត ខេត្តកណ្តាល ដែលប្រជាជនតែងតែប្រារព្ធការសម្តែងជារៀងរាល់ឆ្នាំដើម្បីសុំសេចក្តីសុខ សុំទឹកភ្លៀង និងសុំឱ្យការដាំដុះទទួលបានទិន្នផលល្អ។ ដោយមើលឃើញពីតម្លៃវប្បធម៌ដ៏វិសេសវិសាលនិងហានិភ័យនៃការបាត់បង់ ល្ខោនខោលវត្តស្វាយអណ្តែត ត្រូវបានអង្គការយូណេស្កូ (UNESCO) ចុះក្នុងបញ្ជីបេតិកភណ្ឌវប្បធម៌អរូបីនៃមនុស្សជាតិដែលត្រូវការសង្គ្រោះបន្ទាន់នៅឆ្នាំ ២០១៨។","category":"History","contributor":"Furina","contributor_kh":"","place":"Kandal","place_kh":"កណ្តាល","photo_url":"https://qmwjgundjugwouoybobp.supabase.co/storage/v1/object/public/photos/fd0025a7-f224-4af1-80dd-5601f664569c/719fe73e-501e-4d29-ae12-429f1b752884.webp","created_at":"2026-10-18T10:45:49.141866+00:00","owner":"fd0025a7-f224-4af1-80dd-5601f664569c","phases":null,"characters":null,"garments":null,"display_order":null,"photo_is_ai":false,"sources":"Ministry of Culture and Fine Arts, Cambodia, Local community records of Wat Svay Andet","sources_kh":"ក្រសួងវប្បធម៌ និងវិចិត្រសិល្បៈ នៃព្រះរាជាណាចក្រកម្ពុជា","status":"published","review_note":null}, 
 {"id":"ade690eb-a9fb-4082-b370-af04b4176aee","title":"Performance Dynamics, Staging, and Musical Structure of Lakhon Bassac","title_kh":"ទម្រង់នៃការសម្តែង ការរៀបចំឆាក និងរចនាសម្ព័ន្ធតន្ត្រីនៃល្ខោនបាសាក់","description":"The performance of Lakhon Bassac is a dynamic, multi-layered theatrical tradition that begins with the sacred Tvay Kru ritual and Hom Rong musical overture to pay homage to ancestral arts spirits and summon the audience before opening on raised wooden stages adorned with hand-painted forest or palace canvas backdrops. Characterized by stark visual contrasts, performers don ornate sequined gowns and crowns for royalty, while villains (Yeak) wear fierce, high-contrast facial paint (black, red, and white), and clowns (Neak Bomi) wear humble folk attire to execute spontaneous slapstick comedy. Staging mechanics combine fluid classical hand gestures (Kbach), acrobatic weapon battles, and high-pitched operatic singing accompanied by a live side-stage ensemble where the heavy skor bassac barrel drum, tro fiddles, gongs, and khim dulcimer create both melody and physical sound effects—such as mimicking giant footsteps, thunder, and clashing swords—for unscripted, overnight narratives drawn from Jataka tales and the Reamker.","description_kh":"ការសម្តែងល្ខោនបាសាក់ គឺជាទស្សនីយភាពសិល្បៈប្រជាប្រិយដែលមានរស់រវើក ដោយចាប់ផ្តើមឡើងដោយពិធី \\"ថ្វាយគ្រូ\\" និងការប្រគំបទ \\"ហោមរោង\\" ដើម្បីបន់ស្រន់គ្រូដើម និងដាស់តឿនទស្សនិកជន មុនពេលបើកវាំងនននៅលើរោងឈើដែលមានផ្ទាំងគំនូររាជវាំង ឬព្រៃភ្នំជាផ្ទៃខាងក្រោយ។ ទម្រង់ល្ខោននេះមានលក្ខណៈពិសេសត្រង់ការប្រើប្រាស់ពណ៌ផ្ទុយគ្នាយ៉ាងច្បាស់ ដោយតួអង្គព្រះរាជបុត្រ និងព្រះនាងស្លៀកពាក់ប៉ាក់ឌិន និងពាក់ម្កុដយ៉ាងប្រណីត ខណៈតួអង្គយក្សលាបម្សៅមុខយ៉ាងក្រាស់ (ពណ៌ខ្មៅ ក្រហម និងស) ដើម្បីបង្ហាញពីភាពកាចសាហាវ ហើយតួកំប្លែងប្រើប្រាស់កាយវិការធម្មជាតិ និងការបង្កើតសំណើចភ្លាមៗនៅលើឆាក។ ដំណើរការសម្តែងបានរួមបញ្ចូលគ្នារវាងកាយវិការល្វត់ល្វន់បែបបុរាណ ការលោតផ្លោះប្រយុទ្ធបែបក្បាច់គុន និងការច្រៀងអូប៉េរ៉ាក្តែងៗ អមដោយវង់តន្ត្រីផ្ទាល់ដែលមានឧបករណ៍សំខាន់ៗដូចជា ស្គរបាសាក់ ទ្រ គង និងឃឹម ដែលមិនត្រឹមតែប្រគំបទចម្រៀងប៉ុណ្ណោះទេ ប៉ុន្តែថែមទាំងបង្កើតសំឡេងអមដូចជា សំឡេងជើងយក្សដើរ សំឡេងផ្គរលាន់ និងសំឡេងកាប់ដាវ សម្រាប់សាច់រឿងច្នៃភ្លាមៗដែលដកស្រង់ចេញពីរឿងជាតក និងរឿងរាមកេរ្តិ៍ ដែលអាចសម្តែងអូសបន្លាយពេញមួយយប់។","category":"Performance","contributor":"Furina","contributor_kh":"","place":"Phnom Penh","place_kh":"ភ្នំពេញ","photo_url":"https://qmwjgundjugwouoybobp.supabase.co/storage/v1/object/public/photos/10d83e38-4068-4c96-a48e-c3d94543e84c/c529aea9-dc79-4704-912f-12be70a337bc.webp","created_at":"2026-10-23T04:56:39.41528+00:00","owner":"10d83e38-4068-4c96-a48e-c3d94543e84c","phases":null,"characters":null,"garments":null,"display_order":null,"photo_is_ai":false,"sources":"Ministry of Culture and Fine Arts, Cambodia, Department of Performing Arts (Cambodia),","sources_kh":"ក្រសួងវប្បធម៌ និងវិចិត្រសិល្បៈ, នាយកដ្ឋានសិល្បៈទស្សនីយភាព","status":"published","review_note":null}]'
    );
insert into public.reviewers (user_id) overriding system value
select user_id
from json_populate_recordset(
        null::public.reviewers,
        '[{"user_id":"fd0025a7-f224-4af1-80dd-5601f664569c"}]'
    );
insert into public.profiles (id, created_at, first_name, last_name) overriding system value
select id,
    created_at,
    first_name,
    last_name
from json_populate_recordset(
        null::public.profiles,
        '[{"id":"3b430d71-e6c7-4d71-9464-20e61c9c6ab0","created_at":"2026-11-05T07:17:44.218692+00:00","first_name":"sek","last_name":"Eklim"}, 
 {"id":"e7fa9a4d-0dc9-4e8f-ba14-7e3f4e920c74","created_at":"2026-11-19T04:45:13.427923+00:00","first_name":null,"last_name":null}, 
 {"id":"c1329655-5809-430b-81a9-aff7a6cfe25d","created_at":"2026-11-24T02:46:57.469509+00:00","first_name":null,"last_name":null}, 
 {"id":"d2e81efc-9ed7-4aa1-8c32-4f8d0a7382a4","created_at":"2026-12-03T04:27:57.280703+00:00","first_name":null,"last_name":null}]'
    );
alter table public.entries
add constraint entries_title_check CHECK (
        (
            (title IS NOT NULL)
            AND (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM title
                        )
                    ) >= 3
                )
                AND (
                    char_length(
                        TRIM(
                            BOTH
                            FROM title
                        )
                    ) <= 120
                )
            )
            AND (title !~ '[[:cntrl:]]'::text)
            AND (title ~ '[[:alpha:]\u1780-\u17d3]'::text)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_title_kh_check CHECK (
        (
            (title_kh IS NULL)
            OR (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM title_kh
                        )
                    ) <= 120
                )
                AND (title_kh !~ '[[:cntrl:]]'::text)
                AND (
                    (
                        char_length(
                            TRIM(
                                BOTH
                                FROM title_kh
                            )
                        ) = 0
                    )
                    OR (title_kh ~ '[\u1780-\u17ff]'::text)
                )
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_description_check CHECK (
        (
            (description IS NOT NULL)
            AND (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM description
                        )
                    ) >= 30
                )
                AND (
                    char_length(
                        TRIM(
                            BOTH
                            FROM description
                        )
                    ) <= 2500
                )
            )
            AND (description ~ '[[:alpha:]\u1780-\u17d3]'::text)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_description_kh_check CHECK (
        (
            (description_kh IS NULL)
            OR (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM description_kh
                        )
                    ) <= 2500
                )
                AND (
                    (
                        char_length(
                            TRIM(
                                BOTH
                                FROM description_kh
                            )
                        ) = 0
                    )
                    OR (description_kh ~ '[\u1780-\u17ff]'::text)
                )
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_category_check CHECK (
        (
            (category IS NOT NULL)
            AND (
                category = ANY (
                    ARRAY ['History'::text, 'Performance'::text, 'Music'::text, 'Costume'::text, 'Oral History'::text]
                )
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_place_pair_check CHECK (
        (
            (place IS NOT NULL)
            AND (place_kh IS NOT NULL)
            AND (
                (
                    (place = 'Cambodia'::text)
                    AND (place_kh = 'កម្ពុជា'::text)
                )
                OR (
                    (place = 'Banteay Meanchey'::text)
                    AND (place_kh = 'បន្ទាយមានជ័យ'::text)
                )
                OR (
                    (place = 'Battambang'::text)
                    AND (place_kh = 'បាត់ដំបង'::text)
                )
                OR (
                    (place = 'Kampong Cham'::text)
                    AND (place_kh = 'កំពង់ចាម'::text)
                )
                OR (
                    (place = 'Kampong Chhnang'::text)
                    AND (place_kh = 'កំពង់ឆ្នាំង'::text)
                )
                OR (
                    (place = 'Kampong Speu'::text)
                    AND (place_kh = 'កំពង់ស្ពឺ'::text)
                )
                OR (
                    (place = 'Kampong Thom'::text)
                    AND (place_kh = 'កំពង់ធំ'::text)
                )
                OR (
                    (place = 'Kampot'::text)
                    AND (place_kh = 'កំពត'::text)
                )
                OR (
                    (place = 'Kandal'::text)
                    AND (place_kh = 'កណ្តាល'::text)
                )
                OR (
                    (place = 'Kep'::text)
                    AND (place_kh = 'កែប'::text)
                )
                OR (
                    (place = 'Koh Kong'::text)
                    AND (place_kh = 'កោះកុង'::text)
                )
                OR (
                    (place = 'Kratié'::text)
                    AND (place_kh = 'ក្រចេះ'::text)
                )
                OR (
                    (place = 'Mondulkiri'::text)
                    AND (place_kh = 'មណ្ឌលគិរី'::text)
                )
                OR (
                    (place = 'Oddar Meanchey'::text)
                    AND (place_kh = 'ឧត្តរមានជ័យ'::text)
                )
                OR (
                    (place = 'Pailin'::text)
                    AND (place_kh = 'ប៉ៃលិន'::text)
                )
                OR (
                    (place = 'Phnom Penh'::text)
                    AND (place_kh = 'ភ្នំពេញ'::text)
                )
                OR (
                    (place = 'Preah Sihanouk'::text)
                    AND (place_kh = 'ព្រះសីហនុ'::text)
                )
                OR (
                    (place = 'Preah Vihear'::text)
                    AND (place_kh = 'ព្រះវិហារ'::text)
                )
                OR (
                    (place = 'Prey Veng'::text)
                    AND (place_kh = 'ព្រៃវែង'::text)
                )
                OR (
                    (place = 'Pursat'::text)
                    AND (place_kh = 'ពោធិ៍សាត់'::text)
                )
                OR (
                    (place = 'Ratanakiri'::text)
                    AND (place_kh = 'រតនគិរី'::text)
                )
                OR (
                    (place = 'Siem Reap'::text)
                    AND (place_kh = 'សៀមរាប'::text)
                )
                OR (
                    (place = 'Stung Treng'::text)
                    AND (place_kh = 'ស្ទឹងត្រែង'::text)
                )
                OR (
                    (place = 'Svay Rieng'::text)
                    AND (place_kh = 'ស្វាយរៀង'::text)
                )
                OR (
                    (place = 'Takeo'::text)
                    AND (place_kh = 'តាកែវ'::text)
                )
                OR (
                    (place = 'Tboung Khmum'::text)
                    AND (place_kh = 'ត្បូងឃ្មុំ'::text)
                )
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_contributor_check CHECK (
        (
            (contributor IS NOT NULL)
            AND (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM contributor
                        )
                    ) >= 1
                )
                AND (
                    char_length(
                        TRIM(
                            BOTH
                            FROM contributor
                        )
                    ) <= 100
                )
            )
            AND (contributor !~ '[[:cntrl:]]'::text)
            AND (
                contributor !~* '(www\.|https?:|\.(com|net|org|edu|gov|info|biz|io|co|kh|app|dev)($|[^a-zA-Z0-9.]))'::text
            )
            AND (
                TRIM(
                    BOTH
                    FROM contributor
                ) ~ '^([[:alnum:] .,;''&()-]|[\u00a0-\u024f\u0300-\u036f\u1780-\u17ff])+$'::text
            )
            AND (contributor !~* '\munknown\M'::text)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_contributor_kh_check CHECK (
        (
            (contributor_kh IS NULL)
            OR (
                (
                    char_length(
                        TRIM(
                            BOTH
                            FROM contributor_kh
                        )
                    ) <= 100
                )
                AND (contributor_kh !~ '[[:cntrl:]]'::text)
                AND (
                    (
                        char_length(
                            TRIM(
                                BOTH
                                FROM contributor_kh
                            )
                        ) = 0
                    )
                    OR (contributor_kh ~ '[\u1780-\u17ff]'::text)
                )
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_photo_is_ai_check CHECK ((photo_is_ai IS NOT NULL)) NOT VALID;
alter table public.entries
add constraint entries_photo_url_check CHECK (
        (
            (photo_url IS NOT NULL)
            AND (
                (photo_url ~* '^https?://\S+$'::text)
                OR (
                    photo_url ~ '^/entries/[A-Za-z0-9_.-]+\.(jpg|jpeg|png|webp)$'::text
                )
            )
            AND (photo_url !~ '[<>]'::text)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_title_letters_numbers_spaces_check CHECK (
        (
            (title IS NOT NULL)
            AND (title = btrim(title))
            AND has_valid_entry_title(title)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_status_check CHECK (
        (
            status = ANY (
                ARRAY ['pending'::text, 'published'::text, 'returned'::text]
            )
        )
    ) NOT VALID;
alter table public.profiles
add constraint profiles_first_name_check CHECK (
        (
            (first_name IS NULL)
            OR (
                (char_length(first_name) >= 1)
                AND (char_length(first_name) <= 60)
            )
        )
    ) NOT VALID;
alter table public.profiles
add constraint profiles_last_name_check CHECK (
        (
            (last_name IS NULL)
            OR (
                (char_length(last_name) >= 1)
                AND (char_length(last_name) <= 60)
            )
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_review_note_length CHECK (
        (
            (review_note IS NULL)
            OR (char_length(review_note) <= 500)
        )
    ) NOT VALID;
alter table public.entries
add constraint entries_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) NOT VALID;
alter table public.reviewers
add constraint reviewers_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) NOT VALID;
alter table public.profiles
add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE NOT VALID;
alter table public.entries enable row level security;
alter table public.reviewers enable row level security;
alter table public.profiles enable row level security;
drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries" on public.entries as PERMISSIVE for
SELECT to public using (
        (
            (status = 'published'::text)
            OR (
                (
                    SELECT auth.uid() AS uid
                ) = owner
            )
            OR (
                SELECT is_reviewer() AS is_reviewer
            )
        )
    );
drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries" on public.entries as PERMISSIVE for
INSERT to authenticated with check (
        (
            (
                (
                    SELECT auth.uid() AS uid
                ) = owner
            )
            AND (status = 'pending'::text)
        )
    );
drop policy if exists "owners delete their own entries" on public.entries;
create policy "owners delete their own entries" on public.entries as PERMISSIVE for DELETE to public using ((auth.uid() = owner));
drop policy if exists "owners edit their own entries" on public.entries;
create policy "owners edit their own entries" on public.entries as PERMISSIVE for
UPDATE to authenticated using (
        (
            (
                SELECT auth.uid() AS uid
            ) = owner
        )
    ) with check (
        (
            (
                (
                    SELECT auth.uid() AS uid
                ) = owner
            )
            AND (
                (status = 'pending'::text)
                OR (
                    SELECT is_reviewer() AS is_reviewer
                )
            )
        )
    );
drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles as PERMISSIVE for
SELECT to authenticated using ((id = auth.uid()));
drop policy if exists "contributors delete their own photos" on storage.objects;
create policy "contributors delete their own photos" on storage.objects as PERMISSIVE for DELETE to authenticated using (
    (
        (bucket_id = 'photos'::text)
        AND (
            (storage.foldername(name)) [1] = (
                SELECT (auth.uid())::text AS uid
            )
        )
    )
);
drop policy if exists "contributors upload into their own folder" on storage.objects;
create policy "contributors upload into their own folder" on storage.objects as PERMISSIVE for
INSERT to authenticated with check (
        (
            (bucket_id = 'photos'::text)
            AND (
                (storage.foldername(name)) [1] = (
                    SELECT (auth.uid())::text AS uid
                )
            )
        )
    );
drop policy if exists photos_delete_own on storage.objects;
create policy photos_delete_own on storage.objects as PERMISSIVE for DELETE to authenticated using (
    (
        (bucket_id = 'photos'::text)
        AND (
            (storage.foldername(name)) [1] = (
                (
                    SELECT auth.uid() AS uid
                )
            )::text
        )
    )
);
drop policy if exists photos_insert_own on storage.objects;
create policy photos_insert_own on storage.objects as PERMISSIVE for
INSERT to authenticated with check (
        (
            (bucket_id = 'photos'::text)
            AND (
                (storage.foldername(name)) [1] = (
                    (
                        SELECT auth.uid() AS uid
                    )
                )::text
            )
        )
    );
drop trigger if exists on_auth_user_created_profile on auth.users;
CREATE TRIGGER on_auth_user_created_profile
AFTER
INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION create_profile_for_new_user();
revoke all on table public.entries
from anon,
    authenticated;
grant delete,
    insert,
    maintain,
    references,
    select,
    trigger,
    truncate,
    update on table public.entries to anon;
grant delete,
    insert,
    maintain,
    references,
    select,
    trigger,
    truncate,
    update on table public.entries to authenticated;
revoke all on table public.reviewers
from anon,
    authenticated;
grant delete,
    insert,
    maintain,
    references,
    select,
    trigger,
    truncate,
    update on table public.reviewers to anon;
grant delete,
    insert,
    maintain,
    references,
    select,
    trigger,
    truncate,
    update on table public.reviewers to authenticated;
revoke all on table public.profiles
from anon,
    authenticated;
grant select on table public.profiles to authenticated;
revoke all on function has_only_letters_numbers_spaces(text)
from public,
    anon,
    authenticated;
grant execute on function has_only_letters_numbers_spaces(text) to public;
grant execute on function has_only_letters_numbers_spaces(text) to anon;
grant execute on function has_only_letters_numbers_spaces(text) to authenticated;
revoke all on function has_valid_entry_title(text)
from public,
    anon,
    authenticated;
grant execute on function has_valid_entry_title(text) to public;
grant execute on function has_valid_entry_title(text) to anon;
grant execute on function has_valid_entry_title(text) to authenticated;
revoke all on function is_reviewer()
from public,
    anon,
    authenticated;
grant execute on function is_reviewer() to public;
grant execute on function is_reviewer() to anon;
grant execute on function is_reviewer() to authenticated;
revoke all on function create_profile_for_new_user()
from public,
    anon,
    authenticated;
revoke all on function review_entry(uuid, text, text)
from public,
    anon,
    authenticated;
grant execute on function review_entry(uuid, text, text) to authenticated;
insert into storage.buckets (
        id,
        name,
        public,
        file_size_limit,
        allowed_mime_types
    )
values (
        'photos',
        'photos',
        't',
        '5242880',
        '{image/jpeg,image/png,image/webp}'
    ) on conflict (id) do nothing;
commit;