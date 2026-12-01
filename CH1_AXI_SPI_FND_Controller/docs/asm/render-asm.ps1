Add-Type -AssemblyName System.Drawing
foreach ($name in @('spi-master-asm','spi-slave-asm')) {
    [xml]$xml = Get-Content -LiteralPath (Join-Path $PSScriptRoot "$name.drawio") -Raw
    $cells = $xml.mxfile.diagram.mxGraphModel.root.mxCell
    $nodes = @{}
    $bitmap = [Drawing.Bitmap]::new(2220,1940)
    $g = [Drawing.Graphics]::FromImage($bitmap)
    $g.Clear([Drawing.Color]::White)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $pen = [Drawing.Pen]::new([Drawing.Color]::Black,3)
    $arrowPen = [Drawing.Pen]::new([Drawing.Color]::Black,3)
    $arrowPen.CustomEndCap = [Drawing.Drawing2D.AdjustableArrowCap]::new(5,6)
    $font = [Drawing.Font]::new('Arial',18,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
    $format = [Drawing.StringFormat]::new()
    $format.Alignment = 'Center'; $format.LineAlignment = 'Center'
    foreach ($c in $cells | Where-Object vertex -eq '1') {
        $v=$c.mxGeometry
        $nodes[$c.id]=@{x=[float]$v.x;y=[float]$v.y;w=[float]$v.width;h=[float]$v.height;cell=$c}
    }
    function Anchor($n,$x,$y) { return [Drawing.PointF]::new(($n.x+$n.w*$x),($n.y+$n.h*$y)) }
    foreach ($c in $cells | Where-Object edge -eq '1') {
        $style=@{}; foreach($part in $c.style.Split(';')) { if($part -match '^([^=]+)=(.*)$') {$style[$Matches[1]]=$Matches[2]} }
        $a=Anchor $nodes[$c.source] ([float]$style.exitX) ([float]$style.exitY)
        $b=Anchor $nodes[$c.target] ([float]$style.entryX) ([float]$style.entryY)
        $points=[Collections.Generic.List[Drawing.PointF]]::new(); $points.Add($a)
        foreach($pt in $c.mxGeometry.Array.mxPoint) {if($null -ne $pt) {$points.Add([Drawing.PointF]::new([float]$pt.x,[float]$pt.y))}}
        if($points.Count -eq 1 -and $a.X -ne $b.X -and $a.Y -ne $b.Y) {
            if($style.exitY -eq '1') {$points.Add([Drawing.PointF]::new($a.X,$b.Y))}
            else {$points.Add([Drawing.PointF]::new($b.X,$a.Y))}
        }
        $points.Add($b); $g.DrawLines($arrowPen,$points.ToArray())
        if($c.value) {
            $p=$points[1]; $lx=($a.X+$p.X)/2; $ly=($a.Y+$p.Y)/2
            $rect=[Drawing.RectangleF]::new($lx-16,$ly-14,32,28)
            $g.FillRectangle([Drawing.Brushes]::White,$rect)
            $g.DrawString($c.value,$font,[Drawing.Brushes]::Black,$rect,$format)
        }
    }
    foreach($n in $nodes.Values) {
        $c=$n.cell; $x=$n.x;$y=$n.y;$w=$n.w;$h=$n.h
        $rect=[Drawing.RectangleF]::new($x,$y,$w,$h)
        if($c.style -match '^ellipse;') {$g.FillEllipse([Drawing.Brushes]::Black,$rect); continue}
        if($c.style -match '^rhombus;') {
            [Drawing.PointF[]]$p=@([Drawing.PointF]::new(($x+$w/2),$y),[Drawing.PointF]::new(($x+$w),($y+$h/2)),[Drawing.PointF]::new(($x+$w/2),($y+$h)),[Drawing.PointF]::new($x,($y+$h/2)))
            $g.FillPolygon([Drawing.Brushes]::White,$p);$g.DrawPolygon($pen,$p)
        } elseif($c.style -notmatch '^text;') {
            $color=if($c.style -match '#d5e8d4') {'#d5e8d4'} else {'#dae8fc'}
            $brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($color))
            if($c.style -match '^rounded=1;') {
                $r=22; $shape=[Drawing.Drawing2D.GraphicsPath]::new()
                $shape.AddArc($x,$y,$r,$r,180,90); $shape.AddArc(($x+$w-$r),$y,$r,$r,270,90)
                $shape.AddArc(($x+$w-$r),($y+$h-$r),$r,$r,0,90); $shape.AddArc($x,($y+$h-$r),$r,$r,90,90);$shape.CloseFigure()
                $g.FillPath($brush,$shape);$g.DrawPath($pen,$shape);$shape.Dispose()
            } else {$g.FillRectangle($brush,$rect);$g.DrawRectangle($pen,$x,$y,$w,$h)}
            $brush.Dispose()
        }
        $label=$c.value.Replace('<br>',"`n")
        $textRect=[Drawing.RectangleF]::new(($x+10),($y+5),($w-20),($h-10))
        $size=$g.MeasureString($label,$font,[Drawing.SizeF]::new(($w-20),10000),$format)
        if($size.Height -gt ($h-10)) {Write-Warning "Text overflow: $name / $($c.id)"}
        $g.DrawString($label,$font,[Drawing.Brushes]::Black,$textRect,$format)
    }
    $bitmap.Save((Join-Path $PSScriptRoot "$name.drawio.png"),[Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose();$bitmap.Dispose();$font.Dispose();$pen.Dispose();$arrowPen.Dispose();$format.Dispose()
}
