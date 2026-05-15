# 文件名: E:/qtproject/class/CLSNet/agent/call_agent.py
import sys
import os
import io  # 🌟 引入 io 模块

# =========================================================
# 🌟 核心修复：强制 Python 的标准输出和错误流使用 UTF-8 编码
# 彻底解决 Windows 下 QProcess 接收 emoji 和中文报错的问题
# =========================================================
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
sys.stderr = io.TextIOWrapper(sys.stderr.buffer, encoding='utf-8')

from scias_agent import SCIASVisionAgent

# ⚠️ 务必填入你刚在智谱申请的 API Key
API_KEY = "eb0ad39ce9a84dd48e05e2a09f769a8b.dnytlMU4GDR1JCrl"

def main():
    if len(sys.argv) < 2:
        print("❌ 缺少 targetMode 参数")
        return

    mode = int(sys.argv[1]) # C++ 传过来的 1 或 0
    agent = SCIASVisionAgent(api_key=API_KEY)

    if mode == 1:
        img_path = "./pic/Fig4_Teacher_Diversity.png"
        role = "Teacher"
    else:
        img_path = "./pic/Fig2_Student_Differentiation.png"
        role = "Student"

    # 检查图片是否存在
    if not os.path.exists(img_path):
        print(f"❌ 找不到分析图表: {img_path}，请先在数据分析页面生成它！")
        return

    # 调用智谱 GLM-4V 视觉大模型
    try:
        report = agent.get_expert_evaluation_from_image(role=role, image_path=img_path)
        # 这里 print 的内容，就是 C++ process.readAllStandardOutput() 抓取到的字符串
        print(report)
    except Exception as e:
        print(f"❌ 大模型接口调用异常: {str(e)}")

if __name__ == "__main__":
    main()