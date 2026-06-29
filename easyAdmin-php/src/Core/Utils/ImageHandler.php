<?php

namespace App\Core\Utils;

class ImageHandler
{
    // images.php  - COPILOT REV 2026-02-16

    public function processImage($imagePath, $width, $height, $mode = 'resize', $scaleUp = false)
    {
        $absolutePath = $_SERVER['DOCUMENT_ROOT'] . $imagePath;

        if (!file_exists($absolutePath)) {
            // MAI fare echo in una funzione che genera immagini
            return null;
        }

        list($origW, $origH, $imageType) = getimagesize($absolutePath);

        // Carica l'immagine
        switch ($imageType) {
            case IMAGETYPE_JPEG:
                $image = imagecreatefromjpeg($absolutePath);
                break;
            case IMAGETYPE_PNG:
                $image = imagecreatefrompng($absolutePath);
                break;
            case IMAGETYPE_WEBP:
                $image = imagecreatefromwebp($absolutePath);
                break;
            case IMAGETYPE_GIF:
                $image = imagecreatefromgif($absolutePath);
                break;
            default:
                return null;
        }

        if (!$image) return null;

        // --- CORREZIONE LOGICA DIMENSIONI ---
        // Se w o h sono 0, manteniamo le dimensioni originali
        if ($width <= 0 && $height <= 0) return $image;

        // Se una delle due è 0, calcoliamo la proporzionale
        if ($width <= 0)  $width = (int)round($origW * ($height / $origH));
        if ($height <= 0) $height = (int)round($origH * ($width / $origW));

        if ($mode === 'resize') {
            $scaleW = $width / $origW;
            $scaleH = $height / $origH;
            $scaleFactor = min($scaleW, $scaleH);

            if (!$scaleUp && $scaleFactor > 1) {
                $scaleFactor = 1;
            }

            $finalW = (int)max(1, round($origW * $scaleFactor));
            $finalH = (int)max(1, round($origH * $scaleFactor));

            $processedImage = imagescale($image, $finalW, $finalH);
            imagedestroy($image); // Libera memoria

        } elseif ($mode === 'crop') {
            // Impedisce di croppare più dell'originale se scaleUp è false
            $targetW = (!$scaleUp && $width > $origW) ? $origW : $width;
            $targetH = (!$scaleUp && $height > $origH) ? $origH : $height;

            $cropX = (int)max(0, ($origW - $targetW) / 2);
            $cropY = (int)max(0, ($origH - $targetH) / 2);

            $processedImage = imagecrop($image, [
                'x' => $cropX,
                'y' => $cropY,
                'width' => $targetW,
                'height' => $targetH
            ]);
            imagedestroy($image);
        } else {
            return $image;
        }

        return $processedImage;
    }

    public function applyWatermark($image, $watermarkText = "", $watermarkImage = "", $position = "bottom-right", $maxWidth = null)
    {
        if (!$image) return null;

        // 1. Watermark Testuale (Opzionale)
        if ($watermarkText !== "") {
            $color = imagecolorallocate($image, 255, 255, 255);
            imagestring($image, 5, 10, 10, $watermarkText, $color);
        }

        // 2. Watermark Immagine
        if ($watermarkImage !== "") {
            $wmPath = $_SERVER['DOCUMENT_ROOT'] . $watermarkImage;
            if (!file_exists($wmPath)) return $image;

            list($wmW, $wmH, $wmType) = getimagesize($wmPath);

            switch ($wmType) {
                case IMAGETYPE_PNG:
                    $wm = imagecreatefrompng($wmPath);
                    imagealphablending($wm, false);
                    imagesavealpha($wm, true);
                    break;
                case IMAGETYPE_JPEG:
                    $wm = imagecreatefromjpeg($wmPath);
                    break;
                default:
                    return $image;
            }

            if (!$wm) return $image;

            // Rendiamo il watermark proporzionale all'immagine se troppo grande
            // o se specificato maxWidth
            $imgW = imagesx($image);
            $imgH = imagesy($image);

            // Se non specificato, il watermark non dovrebbe superare il 30% dell'immagine
            $limit = $maxWidth ?? ($imgW * 0.75);
            $scale = ($wmW > $limit) ? ($limit / $wmW) : 1;

            $finalWmW = (int)max(1, round($wmW * $scale));
            $finalWmH = (int)max(1, round($wmH * $scale));

            $wmResized = imagescale($wm, $finalWmW, $finalWmH);
            imagedestroy($wm);

            // Posizionamento
            switch ($position) {
                case "top-left":
                    $wmX = 10;
                    $wmY = 10;
                    break;
                case "top-right":
                    $wmX = $imgW - $finalWmW - 10;
                    $wmY = 10;
                    break;
                case "bottom-left":
                    $wmX = 10;
                    $wmY = $imgH - $finalWmH - 10;
                    break;
                case "bottom-right":
                case "center":
                case "default":
                    $wmX = ($imgW - $finalWmW) / 2;
                    $wmY = ($imgH - $finalWmH) / 2;
                    break;
            }

            // Manteniamo la trasparenza del PNG
            imagecopy(
                $image,
                $wmResized,
                (int)$wmX,
                (int)$wmY,
                0,
                0,
                (int)$finalWmW,
                (int)$finalWmH
            );

            imagedestroy($wmResized);
        }

        return $image;
    }
}
