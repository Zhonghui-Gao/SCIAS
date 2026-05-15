import base64
from openai import OpenAI

class SCIASVisionAgent:
    def __init__(self, api_key):
        # 🌟 如果你用 SiliconFlow，base_url 就是这个；如果是其他平台，换成对应的
        self.client = OpenAI(
            api_key=api_key,
            base_url="https://open.bigmodel.cn/api/paas/v4" 
        )

    # 🌟 新增：把本地图片变成 AI 认识的格式
    def _encode_image(self, image_path):
        with open(image_path, "rb") as image_file:
            return base64.b64encode(image_file.read()).decode('utf-8')

    def get_expert_evaluation_from_image(self, role, image_path):
        # 1. 把你的生成好的图表图片转成 Base64
        try:
            base64_image = self._encode_image(image_path)
        except Exception as e:
            return f"❌ 读取图表图片失败：{e}"

        # 2. 灵魂提示词（告诉它怎么看图）
        base_setting = f"""
        【角色设定】
        你现在是基于 SCIAS（智慧课堂互动分析系统）的资深多模态教育督导专家。
        请直接阅读发给你的学术折线图，结合SCIAS{role}行为评价维度以及图表中的“时间轴走向”和“曲线突变（如飙升/骤降）”进行严格的学术诊断。
        """
        if role == "Teacher":
            expert_theory = """
            【SCIAS教师行为评价维度】：
            1.编码体系：教学行为（E-Normal 正常讲解、E-Board 板书讲解、E-Book 课本讲解、E-Slides 幻灯片）、辅助行为（W-Board 板书书写、Using-multimedia 多媒体）。
            2.核心指标：【教学模式丰富度指数 - 香农熵 $H(t)$】。在本文的研究中将其映射至智慧课堂场景，若教师在设定时间窗口 t(如 3-5 分钟)内展现的行为种类越多、各类行为的时间分配越均衡，
            则该时段的教学行为熵值越高。衡量时间窗口（如 3 分钟）内各类行为的时间占比，计算香农熵 H(t) 作为教学模式的丰富度指标。
            3.诊断准则：
            - 低位运行（$H(t) < 0.8$）：说明教学手段极度单一（如一直在 E-Normal 灌输），极易导致学生认知疲劳与注意力衰减。
            - 高位波动（$H(t) > 1.0$）：说明高频切换了教学与辅助行为，有效维系了课堂认知投入水平。
            【视觉分析焦点】：紧盯$H(t)$折线何时处于低谷，何时出现明显爬升。
            """
        else: # Student
            expert_theory = """
            【SCIAS学生行为评价维度】：
            1.编码体系：学生行为（Attend 专注、Writing 写字、Bow-Head 低头、Using-Phone 使用手机、Yawn 打哈欠、Sleeping 睡觉）。
            2.核心指标：
            - 【课堂参与度 E(t)】（域值 0-100）。反映课堂整体的平均认知投入水平。
            - 【课堂状态分化指数 CDI(t)】（域值 0-1.35，即行为权重的标准差）。衡量学生行为的离散程度，CDI 越高说明学生状态越分化，两极分化越严重。
            3.诊断准则：
            - E(t) 高且 CDI(t) 低：理想状态，学生普遍保持较高的参与度且状态较为同步。
            - E(t) 低且 CDI(t) 低：极端脱轨，学生普遍分心但状态较为一致。
            - CDI(t) 显著提高：两极分化，部分学生高度参与而部分学生严重脱轨。
            【视觉分析焦点】：紧盯 $CDI$ 曲线是否突破高位预警线，以及此时$E(t)$均值曲线是上升还是坠落（两者博弈关系）。
            """
        # 🌟 3. 制定强制输出规范
        output_format = """
        【强制输出格式】（严格控制在300字以内）：
        【图表走势洞察】：（首先概括整体的数据特征洞察,必须指出具体的时间段特征，
        例如：
        课堂前xx分钟教学模式丰富度（香农熵H(t)）维持在xx的区间内，该区间的教学行为怎么样怎么样；但第xx分钟后熵值骤降/上升，第xx分钟降至（远低于0.8阈值），表明后期教学模式极度单一/丰富，易引发学生认知疲劳/认知兴趣。
        【教学干预建议】：（必须调用 SCIAS 编码体系中的具体术语，例如：在教师行为评价中：“建议教师增加 W-Board 板书时间...”，在学生行为评价中：“提升E(t)；同时通过分层任务设计，缩小CDI(t)，优化课堂同步性，缓解分化问题”）。
        """

        # 组合最终的系统提示词
        system_prompt = base_setting + expert_theory + output_format
        user_prompt_text = f"这是当前课堂的【{role}端】AI 行为多维分析图表，请专家结合图表的时间轴和折线趋势给出专业报告。"
        try:
            print(f"👁️ 正在呼叫多模态视觉大模型，直接分析 {image_path} 的图像内容...")
            
            # 3. 构造视觉 API 专属的请求格式
            response = self.client.chat.completions.create(
                model="glm-4.6v", # 🌟 替换为该平台支持的视觉模型 (如 deepseek-vl2 或 Qwen/Qwen2-VL-7B-Instruct)
                messages=[
                    {"role": "system", "content": system_prompt},
                    {
                        "role": "user",
                        "content": [
                            {"type": "text", "text": user_prompt_text},
                            {
                                "type": "image_url",
                                "image_url": {
                                    "url": f"data:image/png;base64,{base64_image}"
                                }
                            }
                        ]
                    }
                ],
                stream=False,
                temperature=0.8,
                top_p=0.6,
                extra_body={
                    "thinking": {
                        "type": "enabled",
                        "clear_thinking": True
                    }
                }
            )
            
            reply = response.choices[0].message.content
            return reply.strip()
            
        except Exception as e:
            return f"❌ 视觉智能体分析失败，错误信息: {e}"