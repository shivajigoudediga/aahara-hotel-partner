package com.aahar.hotelpartner.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/uploads")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class FileUploadController {

    private static final String IMAGE_WEBP_VALUE = "image/webp";

    private static final Set<String> ALLOWED_CONTENT_TYPES = Set.of(
            MediaType.IMAGE_JPEG_VALUE,
            MediaType.IMAGE_PNG_VALUE,
            MediaType.IMAGE_GIF_VALUE,
            IMAGE_WEBP_VALUE
    );

    @Value("${app.upload-dir:uploads}")
    private String uploadDir;

    @PostMapping(value = "/menu-items", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Map<String, String>> uploadMenuItemImage(@RequestParam("file") MultipartFile file)
            throws IOException {
        if (file.isEmpty()) {
            throw new IllegalArgumentException("Image file is required.");
        }

        String contentType = file.getContentType();
        String extension = extensionFor(file.getOriginalFilename(), contentType);
        if (!isAllowedImage(contentType, extension)) {
            throw new IllegalArgumentException("Only JPG, PNG, GIF, and WEBP images are allowed.");
        }

        String storedFileName = UUID.randomUUID() + extension;
        Path targetDirectory = Paths.get(uploadDir, "menu-items").toAbsolutePath().normalize();
        Files.createDirectories(targetDirectory);

        Path targetPath = targetDirectory.resolve(storedFileName).normalize();
        Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

        String imageUrl = ServletUriComponentsBuilder.fromCurrentContextPath()
                .path("/uploads/menu-items/")
                .path(storedFileName)
                .toUriString();

        return ResponseEntity.ok(Map.of("imageUrl", imageUrl));
    }

    private boolean isAllowedImage(String contentType, String extension) {
        if (contentType != null && ALLOWED_CONTENT_TYPES.contains(contentType.toLowerCase(Locale.ROOT))) {
            return true;
        }
        return extension.matches("\\.(jpg|jpeg|png|gif|webp)");
    }

    private String extensionFor(String originalFilename, String contentType) {
        String cleanName = StringUtils.cleanPath(originalFilename == null ? "" : originalFilename);
        int dotIndex = cleanName.lastIndexOf('.');
        if (dotIndex >= 0 && dotIndex < cleanName.length() - 1) {
            String extension = cleanName.substring(dotIndex).toLowerCase(Locale.ROOT);
            if (extension.matches("\\.(jpg|jpeg|png|gif|webp)")) {
                return extension;
            }
        }

        return switch ((contentType == null ? "" : contentType).toLowerCase(Locale.ROOT)) {
            case MediaType.IMAGE_PNG_VALUE -> ".png";
            case MediaType.IMAGE_GIF_VALUE -> ".gif";
            case IMAGE_WEBP_VALUE -> ".webp";
            default -> ".jpg";
        };
    }
}
