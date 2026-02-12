import numpy as np
import matplotlib.pyplot as plt

# https://stackoverflow.com/questions/2566412/find-nearest-value-in-numpy-array
def find_nearest(array, value):
    array = np.asarray(array)
    idx = (np.abs(array - value)).argmin()
    return idx

X_START = 0
X_END = 3
FREQ = 1
SAMPLE_RATE = 8
SAMPLE_STEP = 1/SAMPLE_RATE

# plain old 1 Hz sine wave
x = np.arange(X_START, X_END, 0.01)
y = np.sin(x*2*FREQ*np.pi)

plt.plot(x, y, color='blue')
plt.xlabel("t")
plt.ylabel("V")
plt.title("Boring Signal")
plt.savefig('../images/dsp-1.svg')
#plt.show()

plt.vlines(np.arange(X_START, X_END + SAMPLE_STEP, SAMPLE_STEP), -1, 1, linestyles='dashed')
plt.savefig('../images/dsp-2.svg')
#plt.show()

# periodically sample the sine function
plt.clf()
x = []
y = []
sample_num = 0
sample_val = []
while sample_num < (SAMPLE_RATE * X_END):
    time = sample_num / SAMPLE_RATE
    val = np.sin(time*2*FREQ*np.pi)
    x.append(sample_num)
    y.append(val)
    sample_num += 1
plt.stem(x, y, linefmt='blue')
plt.xlabel("Sample Number")
plt.ylabel("V")
plt.title("Discrete Boring Signal")
plt.savefig('../images/dsp-3.svg')

levels = np.arange(-1.0, 1.0 + 2/7, 2/7)
plt.hlines(levels, 0, sample_num, linestyles='dashed')
plt.savefig('../images/dsp-4.svg')

# quantize the y values
plt.clf()
quantized_y = []
for sample in y:
    quantized_y.append(find_nearest(sample, levels))
plt.plot(x, quantized_y, 'bo-')
plt.xlabel("index")
plt.ylabel("value")
plt.title("Digitized Boring Signal")
plt.savefig('../images/dsp-5.svg')

# 3D plot of I Q
plt.clf()
ax = plt.axes(projection='3d')
x = np.arange(X_START, X_END, 0.01)
y = np.sin(x*2*FREQ*np.pi)
z = np.cos(x*2*FREQ*np.pi)
ax.plot3D(x, y, z)
plt.title("The Whole Signal")
ax.set_xlabel("t")
ax.set_ylabel("I")
ax.set_zlabel("Q")
plt.savefig('../images/dsp-6.svg')
