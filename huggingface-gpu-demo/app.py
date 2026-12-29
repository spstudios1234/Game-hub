import time

import gradio as gr
import spaces
import torch


def format_bytes(value):
    if value is None:
        return "Not reported"
    return f"{value / (1024 ** 3):.2f} GB"


@spaces.GPU(duration=30)
def run_gpu_test():
    """Request a short ZeroGPU allocation and run a small GPU compute test."""
    if not torch.cuda.is_available():
        return (
            "## GPU unavailable\n"
            "The Space did not receive a CUDA GPU for this run. Check that "
            "ZeroGPU hardware is selected in the Space settings and try again."
        )

    device = torch.device("cuda")
    gpu_name = torch.cuda.get_device_name(device)
    properties = torch.cuda.get_device_properties(device)
    total_memory = getattr(properties, "total_memory", None)

    # Bounded matrix test to confirm GPU execution without a large workload.
    size = 1024
    started = time.perf_counter()
    a = torch.rand((size, size), device=device)
    b = torch.rand((size, size), device=device)
    result = torch.matmul(a, b)
    torch.cuda.synchronize()
    elapsed = time.perf_counter() - started

    checksum = float(result[0, 0].item())
    allocated = torch.cuda.memory_allocated(device)
    reserved = torch.cuda.memory_reserved(device)

    return (
        "## GPU test completed\n"
        f"- **GPU:** {gpu_name}\n"
        f"- **CUDA:** {torch.version.cuda or 'Available through runtime'}\n"
        f"- **Matrix test:** {size} × {size}\n"
        f"- **Compute time:** {elapsed:.3f} seconds\n"
        f"- **Total GPU memory:** {format_bytes(total_memory)}\n"
        f"- **Memory allocated:** {format_bytes(allocated)}\n"
        f"- **Memory reserved:** {format_bytes(reserved)}\n"
        f"- **Result check:** {checksum:.6f}\n\n"
        "This confirms a short GPU computation. It does not measure game "
        "streaming performance or guarantee continuous GPU access."
    )


with gr.Blocks(title="Game Hub GPU Test", theme=gr.themes.Soft()) as demo:
    gr.Markdown(
        """
        # 🎮 Game Hub — GPU Test
        Check whether this Hugging Face Space can obtain a GPU allocation.

        **This is a diagnostic benchmark, not a cloud gaming server.**
        """
    )
    run_button = gr.Button("⚡ Run GPU test", variant="primary")
    output = gr.Markdown()
    run_button.click(fn=run_gpu_test, inputs=[], outputs=output)
    gr.Markdown(
        "GPU access is shared and quota-limited. The test runs only when you press the button."
    )


if __name__ == "__main__":
    demo.queue().launch()
