<template>
	<view>
		<view class="uni-flex uni-row" style="-webkit-flex-wrap: wrap;flex-wrap: wrap;">
			<view class="flex-item" v-for="(item,index) in app_list">
				
				<view class="app" @tap="navigateTo(item.path)">
					<view v-if="false">
						<uni-badge class="uni-badge-left-margin" text="new" absolute="rightTop" :offset="[-25, 0]" size="small">
							<view >{{ item.name }}</view>
						</uni-badge>
					</view>
					<view v-else>
						<view >{{ item.name }}</view>
					</view>
				</view>

			</view>
			
<!-- 			<view class="flex-item">
				
				<view class="app" @tap="navigateTo('default/index1')">
					<uni-badge class="uni-badge-left-margin" text="new" absolute="rightTop" :offset="[-30, 0]" size="small">
						<view >BMI计算</view>
					</uni-badge>
				</view>

			</view>
			<view class="flex-item" @tap="navigateTo('ad/ad')">
				<view class="app">距离换算</view>
			</view>
			<view class="flex-item">
				<view class="app">C</view>
			</view>
			<view class="flex-item">
				<view class="app">A</view>
			</view>
			<view class="flex-item">
				<view class="app">B</view>
			</view>
			<view class="flex-item">
				<view class="app">C</view>
			</view>
			<view class="flex-item">
				<view class="app">A</view>
			</view>
			<view class="flex-item">
				<view class="app">B</view>
			</view>
			<view class="flex-item">
				<view class="app">C</view>
			</view> -->
		</view>
	</view>
</template>

<script>
import * as app from "../app"

	export default {
		
		data() {
			console.log(app);
			return {
				app_list: app.default.app_list
			}
		},
		methods: {
			navigateTo(path) {
				console.log(path)
				uni.navigateTo({
					url: "../app/" + path
				})
				// uni.redirectTo({
				// 	url: "../default/index2"
				// });
				// uni.redirectTo({
				// 	url: path
				// });
			}
		}
	}
</script>

<style>
	.flex-item {
		width: 33.3%;
		height: 200rpx;
		margin-top: 10px;
		
		text-align: center;
		line-height: 200rpx;
	}
	
	.app {
		border: 1rpx solid #000;
		margin: 10rpx;
		background-color: #ebebeb;
		text-align: center;
		color: #777;
		font-size: 26rpx;
		border-radius: 3%;
	}
</style>
