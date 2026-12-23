# ล่ากระสือ 3D (Godot 4.8 Starter v16 - Brighter + GitHub Actions)

## สิ่งที่ปรับใน v16
- เพิ่มความสว่างฉากด้วย `DirectionalLight3D` (แสงจันทร์), เพิ่ม `ambient_light_energy` เป็น `1.65`, ลด `fog_density` เหลือ `0.014`
- ปรับสีพื้นและต้นไม้ให้สว่างขึ้น และเพิ่มความสว่างไฟฉาย (`light_energy = 7.0`, `spot_range = 34.0`)
- เปลี่ยน renderer เป็น `gl_compatibility` เพื่อลดปัญหา Vulkan surface หลุดบนมือถือ
- ใส่ไฟล์ `.github/workflows/build-apk.yml` พร้อมแก้ `Name:` เป็น `name:` เพื่อให้ GitHub Actions ทำงานได้ถูกต้อง
