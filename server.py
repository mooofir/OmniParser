from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.responses import JSONResponse
import io
import base64
import torch
from PIL import Image
import uvicorn
from util.utils import check_ocr_box, get_yolo_model, get_caption_model_processor, get_som_labeled_img

# 初始化 FastAPI 应用
app = FastAPI(title="OmniParser API", description="OmniParser screen parsing API", version="1.0")

# 全局变量存储模型
yolo_model = None
caption_model_processor = None

@app.on_event("startup")
async def load_models():
    global yolo_model, caption_model_processor
    # 加载模型
    # 路径根据实际部署情况可能需要调整，这里假设在根目录下运行
    print("Loading YOLO model...")
    yolo_model = get_yolo_model(model_path='weights/icon_detect/model.pt')
    print("Loading Caption model...")
    caption_model_processor = get_caption_model_processor(model_name="florence2", model_name_or_path="weights/icon_caption_florence")
    print("Models loaded successfully.")

@app.post("/parse/")
async def parse_image(
    file: UploadFile = File(...),
    box_threshold: float = Form(0.05),
    iou_threshold: float = Form(0.1),
    use_paddleocr: bool = Form(True),
    imgsz: int = Form(640)
):
    try:
        # 读取图片
        contents = await file.read()
        image_input = Image.open(io.BytesIO(contents)).convert("RGB")
        
        # 处理逻辑，参考 gradio_demo.py
        box_overlay_ratio = image_input.size[0] / 3200
        draw_bbox_config = {
            'text_scale': 0.8 * box_overlay_ratio,
            'text_thickness': max(int(2 * box_overlay_ratio), 1),
            'text_padding': max(int(3 * box_overlay_ratio), 1),
            'thickness': max(int(3 * box_overlay_ratio), 1),
        }

        # OCR 处理
        ocr_bbox_rslt, _ = check_ocr_box(
            image_input, 
            display_img=False, 
            output_bb_format='xyxy', 
            goal_filtering=None, 
            easyocr_args={'paragraph': False, 'text_threshold': 0.9}, 
            use_paddleocr=use_paddleocr
        )
        text, ocr_bbox = ocr_bbox_rslt

        # OmniParser 处理
        dino_labeled_img, label_coordinates, parsed_content_list = get_som_labeled_img(
            image_input, 
            yolo_model, 
            BOX_TRESHOLD=box_threshold, 
            output_coord_in_ratio=True, 
            ocr_bbox=ocr_bbox,
            draw_bbox_config=draw_bbox_config, 
            caption_model_processor=caption_model_processor, 
            ocr_text=text,
            iou_threshold=iou_threshold, 
            imgsz=imgsz
        )
        
        # 构造响应
        # dino_labeled_img 已经是 base64 字符串
        
        # 将 parsed_content_list 转换为更友好的格式 (如果是对象列表)
        # get_som_labeled_img 返回的 parsed_content_list 是一个字典列表，或者根据 utils.py 的实现可能有所不同
        # 在 utils.py 中: parsed_content_list 是 filtered_boxes_elem，它是 [{'type':..., 'bbox':..., 'content':...}, ...]
        
        # 简单转换 bbox tensor 为 list 如果需要
        # 注意: get_som_labeled_img 返回的 parsed_content_list 中的 bbox 已经是 list 或 tensor，需要确保 JSON 可序列化
        
        sanitized_content_list = []
        for item in parsed_content_list:
            sanitized_item = item.copy()
            if isinstance(sanitized_item.get('bbox'), torch.Tensor):
                sanitized_item['bbox'] = sanitized_item['bbox'].tolist()
            sanitized_content_list.append(sanitized_item)

        return JSONResponse(content={
            "omniparser_result": sanitized_content_list,
            "labeled_image": dino_labeled_img,
            "label_coordinates": label_coordinates
        })

    except Exception as e:
        import traceback
        traceback.print_exc()
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
