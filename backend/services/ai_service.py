# 2025-1-15 23:12:41 [Trae] 创建后端AI服务文件
# 2025-1-16 10:30:00 [Trae] 更新AI服务实现，使用正确的Ollama交互方式
# 2025-1-16 14:00:00 [Trae] 添加详细的日志记录功能
# 该文件实现了与Qwen3模型的交互服务

import openai
import os
import logging
from typing import List, Dict, Generator
from config.config import Config

# 配置日志
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class AIService:
    """AI服务类，用于与Qwen3模型交互"""
    
    def __init__(self):
        """初始化AI服务"""
        # 配置OpenAI客户端连接Ollama
        openai.api_key = Config.OPENAI_API_KEY  # Ollama不需要API密钥，但必须提供一个值
        openai.api_base = Config.OPENAI_API_BASE  # Ollama API地址
        self.model_name = Config.MODEL_NAME
        
        logger.info(f"AI服务初始化完成")
        logger.info(f"API地址: {openai.api_base}")
        logger.info(f"模型名称: {self.model_name}")
    
    def generate_response(self, messages: List[Dict[str, str]], stream: bool = False) -> Dict[str, str] | Generator[Dict[str, str], None, None]:
        """
        生成AI响应
        
        Args:
            messages: 对话历史消息列表
            stream: 是否启用流式传输
            
        Returns:
            AI生成的响应或响应流
        """
        try:
            # 记录用户发送的消息
            logger.info("用户发送的消息:")
            for i, msg in enumerate(messages):
                logger.info(f"  [{i+1}] {msg['role']}: {msg['content']}")
            
            logger.info(f"正在调用AI模型: {self.model_name}")
            
            # 调用Qwen3模型
            response = openai.ChatCompletion.create(
                model=self.model_name,
                messages=messages,
                stream=stream,
                temperature=0.7,
                max_tokens=500
            )
            
            if stream:
                # 流式响应处理
                return self._handle_stream_response(response)
            else:
                # 完整响应处理
                content = response.choices[0].message.content
                logger.info(f"AI响应: {content}")
                return {
                    "content": content
                }
        except Exception as e:
            logger.error(f"AI服务错误: {str(e)}")
            raise Exception(f"AI服务错误: {str(e)}")
    
    def _handle_stream_response(self, response) -> Generator[Dict[str, str], None, None]:
        """
        处理流式响应
        
        Args:
            response: OpenAI流式响应对象
            
        Yields:
            包含响应内容的字典
        """
        try:
            full_response = ""
            for chunk in response:
                if chunk.choices[0].delta.get("content"):
                    content = chunk.choices[0].delta.content
                    full_response += content
                    yield {
                        "content": content
                    }
            
            logger.info(f"AI流式响应完整内容: {full_response}")
        except Exception as e:
            logger.error(f"处理流式响应时出错: {str(e)}")
            yield {
                "error": str(e)
            }
    
    def list_models(self) -> List[str]:
        """
        获取可用模型列表
        
        Returns:
            模型ID列表
        """
        # 注意：旧版本openai库可能不支持直接列出Ollama模型
        # 返回配置中指定的模型
        logger.info(f"当前配置的模型: {self.model_name}")
        return [self.model_name]

# 创建AI服务实例
ai_service = AIService()