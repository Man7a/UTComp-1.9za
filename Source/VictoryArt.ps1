# Rasterize headline masks at double resolution. Only the finished compact texture ships.
Add-Type -AssemblyName System.Drawing
$bitmap=[Drawing.Bitmap]::new(1024,512)
$g=[Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode='AntiAlias'
$family=[Drawing.FontFamily]::new('Arial Black')
$labels=@('VICTORY','RED TEAM WINS','BLUE TEAM WINS','GOLDEN FRAG')
for($i=0;$i -lt 4;$i++){
 $path=[Drawing.Drawing2D.GraphicsPath]::new()
 $path.AddString($labels[$i],$family,0,100,[Drawing.PointF]::Empty,[Drawing.StringFormat]::GenericTypographic)
 $r=$path.GetBounds()
 $sx=924/$r.Width
 $sy=110/$r.Height
 $matrix=[Drawing.Drawing2D.Matrix]::new($sx,0,-0.42*$sy,$sy,(68-$r.X*$sx+0.42*$sy*$r.Y),(128*$i+7-$r.Y*$sy))
 $path.Transform($matrix)
 $g.FillPath([Drawing.Brushes]::White,$path)
 $path.Dispose()
}
$data=$bitmap.LockBits([Drawing.Rectangle]::new(0,0,1024,512),'ReadOnly','Format32bppArgb')
$arr=[byte[]]::new(1024*512*4)
[Runtime.InteropServices.Marshal]::Copy($data.Scan0,$arr,0,$arr.Length)
$bitmap.UnlockBits($data)
$g.Dispose();$bitmap.Dispose()
[IO.File]::WriteAllBytes("$PSScriptRoot/Headline.mask",$arr)
node "$PSScriptRoot/victory-art.cjs"
