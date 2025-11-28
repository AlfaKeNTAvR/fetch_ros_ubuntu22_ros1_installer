#!/bin/bash
# Configure ROS One apt repository
sudo apt install curl -y
sudo curl -sSL https://ros.packages.techfak.net/gpg.key -o /etc/apt/keyrings/ros-one-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/ros-one-keyring.gpg] https://ros.packages.techfak.net $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/ros1.list
echo "# deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/ros-one-keyring.gpg] https://ros.packages.techfak.net $(lsb_release -cs) main-dbg" | sudo tee -a /etc/apt/sources.list.d/ros1.list

# Install and setup rosdep
# Do not install python3-rosdep2, which is an outdated version of rosdep shipped via the Ubuntu repositories (instead of ROS)!
sudo apt update -y
sudo apt install python3-rosdep -y
sudo rosdep init

# Define custom rosdep package mapping
echo "yaml https://ros.packages.techfak.net/ros-one.yaml ubuntu" | sudo tee /etc/ros/rosdep/sources.list.d/1-ros-one.list
rosdep update

# Install packages, e.g. ROS desktop
sudo apt install ros-one-desktop -y

sudo apt install make -y

mkdir fetch_freight_ws
cd fetch_freight_ws/
mkdir src
sudo apt-get install python3-catkin-tools
source /opt/ros/one/setup.bash
catkin build
source devel/setup.bash

cd src
sudo apt install git
git clone https://github.com/ZebraDevs/fetch_ros.git
git clone https://github.com/ZebraDevs/fetch_robots.git
git clone https://github.com/ZebraDevs/fetch_tools
git clone https://github.com/ZebraDevs/fetch_msgs.git
git clone https://github.com/ZebraDevs/robot_controllers.git

sudo apt-get install libcurl4-openssl-dev
sudo apt-get install ros-one-joy
sudo apt install libusb-1.0-0-dev
rm -r fetch_ros/fetch_ikfast_plugin/

git clone https://github.com/ZebraDevs/power_msgs.git
git clone https://github.com/uos/sick_tim.git
git clone https://github.com/ros-perception/graft.git
git clone https://github.com/ros-o/navigation.git

sudo apt install ros-one-fetch-navigation # Without this (presumably) tf and tf2 and costmap2d was failing to build.

sudo apt install python3-argcomplete

git clone https://github.com/ros-o/geometry.git
git clone https://github.com/ros-o/geometry2.git

cd ..
catkin build
source devel/setup.bash

# Comment out autodocking (for now):
sed -i 's|^\s*<include file="$(find fetch_open_auto_dock)/launch/auto_dock.launch" />|<!-- & -->|' /home/fetch/fetch_freight_ws/src/fetch_robots/freight_bringup/launch/freight.launch


# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/laser_filter: error while loading shared libraries: libboost_thread.so.1.71.0: cannot open shared object file: No such file or directory
sudo ln -s /usr/lib/x86_64-linux-gnu/libboost_filesystem.so.1.74.0 /usr/lib/x86_64-linux-gnu/libboost_filesystem.so.1.71.0

# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/laser_filter: error while loading shared libraries: libboost_thread.so.1.71.0: cannot open shared object file: No such file or directory
sudo ln -s /usr/lib/x86_64-linux-gnu/libboost_thread.so.1.74.0 /usr/lib/x86_64-linux-gnu/libboost_thread.so.1.71.0

#/home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/laser_filter: error while loading shared libraries: libconsole_bridge.so.0.4: cannot open shared object file: No such file or directory
sudo apt install liburdfdom-tools liburdfdom-dev libconsole-bridge-dev
sudo ln -s /usr/lib/x86_64-linux-gnu/libconsole_bridge.so.1.0 /usr/lib/x86_64-linux-gnu/libconsole_bridge.so.0.4

# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/robot_driver: error while loading shared libraries: liburdfdom_world.so.1.0: cannot open shared object file: No such file or directory
sudo ln -s /usr/lib/x86_64-linux-gnu/liburdfdom_world.so.3.0 /usr/lib/x86_64-linux-gnu/liburdfdom_world.so.1.0

# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/laser_filter: error while loading shared libraries: libtinyxml2.so.6: cannot open shared object file: No such file or directory
sudo ln -s /usr/lib/x86_64-linux-gnu/libtinyxml2.so.9 /usr/lib/x86_64-linux-gnu/libtinyxml2.so.6

# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/robot_driver: error while loading shared libraries: libyaml-cpp.so.0.6: cannot open shared object file: No such file or directory

mkdir tmp
cd tmp/
git clone https://github.com/jbeder/yaml-cpp.git
cd yaml-cpp/

# 0.6.0 version.
git reset --hard aac4df3
mkdir build
cd build
cmake .. -DBUILD_SHARED_LIBS=ON
sudo make install
cd ../../../
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:/usr/local/lib
rm -rf tmp/

# /home/fetch/fetch_freight_ws/devel/lib/fetch_drivers/robot_driver: error while loading shared libraries: libboost_date_time.so.1.71.0: cannot open shared object file: No such file or directory
sudo ln -s /usr/lib/x86_64-linux-gnu/libboost_date_time.so.1.74.0 /usr/lib/x86_64-linux-gnu/libboost_date_time.so.1.71.0

echo "export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:/usr/local/lib" >> devel/setup.bash

# After installing do not catkin clean, just leave the workspace untouched.
