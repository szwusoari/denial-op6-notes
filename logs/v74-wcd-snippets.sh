f=/opt/linux-perpetua-740/sound/soc/codecs/wcd934x.c
echo '=== macros 70-100 ==='; sed -n '70,100p' $f
echo '=== set_channel_map 1900-1965 ==='; sed -n '1900,1965p' $f
echo '=== rx mixer 3290-3345 ==='; sed -n '3290,3345p' $f
echo '=== tx mixer 3770-3830 ==='; sed -n '3770,3830p' $f
echo '=== routes 5670-5720 ==='; sed -n '5670,5720p' $f