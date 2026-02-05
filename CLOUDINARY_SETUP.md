# CLOUDINARY CONFIGURATION TODO

## What is Cloudinary?

Cloudinary is a cloud-based image and video management service. We use it to:
- Upload scent photos from admin panel
- Store and optimize images
- Deliver images efficiently to mobile app

## Step-by-Step Setup (10 minutes)

### 1. Create Account

1. **Sign Up**
   - Visit: https://cloudinary.com/
   - Click "Sign Up Free"
   - Fill in details or sign up with Google
   - Verify email

2. **Access Dashboard**
   - After verification, you'll see your Dashboard
   - Note the account details displayed

### 2. Get Credentials (2 minutes)

1. **Cloud Name**
   - Visible on Dashboard homepage
   - Format: `dxxxxxxx` or custom name
   - **Copy this value**

2. **Create Upload Preset**
   - Click "Settings" (gear icon) in top right
   - Click "Upload" in left sidebar
   - Scroll down to "Upload presets" section
   - Click "Add upload preset"

3. **Configure Preset**
   - **Preset name**: Enter any name (e.g., `fragrance_upload`)
   - **Signing mode**: Select **"Unsigned"** (IMPORTANT!)
   - **Folder**: Enter `fragrance_scents` (optional, for organization)
   - Click "Save"
   - **Copy the preset name**

### 3. Update App Configuration (1 minute)

1. **Open File**
   - Navigate to: `lib/services/cloudinary_service.dart`

2. **Replace Placeholders**
   ```dart
   // BEFORE:
   static const String cloudName = 'YOUR_CLOUD_NAME';
   static const String uploadPreset = 'YOUR_UPLOAD_PRESET';
   
   // AFTER:
   static const String cloudName = 'dxxxxxxx';  // Your cloud name
   static const String uploadPreset = 'fragrance_upload';  // Your preset name
   ```

3. **Save File**

### 4. Test Upload (5 minutes)

1. **Run App**
   ```bash
   flutter run
   ```

2. **Test Image Upload**
   - Login as admin (password: `admin123`)
   - Go to "Scents" tab
   - Click "Add Scent"
   - Tap on image placeholder
   - Select an image from gallery
   - Wait for upload (should show "Uploading image..." dialog)
   - If successful, image URL is saved to scent

3. **Verify in Cloudinary**
   - Go to Cloudinary Dashboard
   - Click "Media Library" in left sidebar
   - You should see uploaded image in `fragrance_scents` folder

## Configuration Details

### Upload URL Structure
```
https://api.cloudinary.com/v1_1/{cloud_name}/image/upload
```

### How Unsigned Upload Works
1. App sends image file to Cloudinary API
2. Includes upload preset (no authentication needed)
3. Cloudinary validates preset and accepts upload
4. Returns secure HTTPS URL to image
5. App saves URL to Firestore

### Folder Organization
All scent images are stored in: `fragrance_scents/`

You can view/manage in Cloudinary Dashboard → Media Library

## Verification Checklist

- [ ] Cloudinary account created
- [ ] Cloud name copied
- [ ] Upload preset created and set to "Unsigned"
- [ ] Preset name copied
- [ ] Values updated in `cloudinary_service.dart`
- [ ] App runs without errors
- [ ] Test image upload successful
- [ ] Image appears in Cloudinary Media Library
- [ ] Image displays in app

## Common Issues

### Issue: "Cloudinary is not configured"
**Cause**: Placeholder values still in code
**Solution**: 
- Check `lib/services/cloudinary_service.dart`
- Ensure you replaced both `cloudName` and `uploadPreset`
- Values should NOT contain "YOUR_" prefix

### Issue: "Upload failed with status 400"
**Cause**: Invalid upload preset or preset is not unsigned
**Solution**:
1. Go to Cloudinary Settings → Upload → Upload presets
2. Find your preset
3. Check "Signing mode" is set to "Unsigned"
4. Save and try again

### Issue: "Upload failed with status 401"
**Cause**: Trying to use signed upload without authentication
**Solution**:
- Unsigned preset must be used
- Check preset settings in Cloudinary
- Ensure preset name matches exactly (case-sensitive)

### Issue: Images not showing in app
**Cause**: Invalid image URL or network issue
**Solution**:
1. Check URL in Firestore (should start with `https://res.cloudinary.com/`)
2. Try opening URL in browser
3. Check internet connection
4. Verify CORS settings in Cloudinary if using web

### Issue: Slow upload
**Cause**: Large image file size
**Solution**:
- Image picker compresses automatically
- Cloudinary optimizes on server
- Consider adding upload progress indicator
- Check network speed

## Advanced Configuration (Optional)

### Add Transformations
In `cloudinary_service.dart`, modify upload request:
```dart
request.fields['transformation'] = 'w_800,h_800,c_fill,q_auto';
```
This resizes images to 800x800 and optimizes quality.

### Add Folder Structure
```dart
request.fields['folder'] = 'fragrance_scents/${DateTime.now().year}';
```
Organizes images by year.

### Add Tags
```dart
request.fields['tags'] = 'scent,mobile';
```
Helps organize and search in Cloudinary.

## Security Notes

### Current Setup
- Uses **unsigned uploads** (no API secret in app)
- Preset limits upload capabilities
- Anyone with preset name could upload (low risk for this app)

### Production Recommendations
1. **Limit Upload Preset**
   - Set max file size (e.g., 10MB)
   - Restrict file types to images only
   - Set allowed formats (jpg, png, webp)

2. **Add Upload Widget Security**
   - Use signed uploads with backend proxy
   - Implement rate limiting
   - Add user authentication check before allowing upload

3. **Monitor Usage**
   - Check Cloudinary Dashboard for unusual activity
   - Set up usage alerts
   - Review media library regularly

## Free Tier Limits

Cloudinary free plan includes:
- 25 GB storage
- 25 GB bandwidth per month
- 2,500 transformations per month

**Estimate**: Good for ~2,500 scent images

## Cost Optimization Tips

1. **Compress Images**
   - Use Cloudinary's automatic quality setting
   - Apply transformations on delivery

2. **Use WebP Format**
   - Smaller file size
   - Supported by modern devices
   - Add to transformation: `f_auto`

3. **Lazy Load Images**
   - Already implemented in app
   - Reduces unnecessary bandwidth

4. **CDN Caching**
   - Cloudinary serves from CDN
   - Cached images don't count toward bandwidth

## Testing Commands

### Test Upload via cURL (Optional)
```bash
curl -X POST "https://api.cloudinary.com/v1_1/YOUR_CLOUD_NAME/image/upload" \
  -F "file=@/path/to/test/image.jpg" \
  -F "upload_preset=YOUR_PRESET_NAME"
```

Expected response: JSON with `secure_url`

## Next Steps

After Cloudinary is configured:
1. Test adding multiple scents with different images
2. Verify images display correctly on different screens
3. Check image loading performance
4. Proceed to testing full user flow

---

**Questions?** Check Cloudinary docs: https://cloudinary.com/documentation/upload_images
